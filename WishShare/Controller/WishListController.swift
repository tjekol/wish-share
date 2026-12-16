//
//  WishListController.swift
//  WishShare
//

import Combine
import Foundation
import PostgREST
import Supabase

@MainActor
final class WishListController: ObservableObject {
    @Published var wishLists: [WishList] = []
    @Published var sharedWishLists: [WishList] = []
    @Published var errorMessage: String?

    /// Navn på eierne av delte lister, slått opp i `profiles`.
    @Published private var ownerNames: [UUID: String] = [:]

    private var isDemo = false
    /// Settes ved henting, slik at interne oppdateringer kan hente på nytt.
    private var currentUserID: UUID?
    /// Deling i demo lever bare i minnet.
    private var demoShares: [UUID: [User]] = [:]

    /// The wishlist with this id, whether it is owned or shared.
    func wishList(id: WishList.ID) -> WishList? {
        wishLists.first { $0.id == id } ?? sharedWishLists.first { $0.id == id }
    }

    /// Own lists can be deleted, but not reserved from.
    func isOwned(_ wishListID: WishList.ID) -> Bool {
        wishLists.contains { $0.id == wishListID }
    }

    func ownerName(for wishList: WishList) -> String? {
        if isDemo {
            return User.mockFriends.first { $0.id == wishList.ownerID }?.name
        }
        return ownerNames[wishList.ownerID]
    }

    init(demoData: Bool = false) {
        if demoData {
            loadDemoData()
        }
    }

    func loadDemoData() {
        isDemo = true
        wishLists = [
            WishList(
                name: "Bursdagsønsker",
                wishes: [
                    Wish(name: "AirPods Pro", description: "Med aktiv støyreduksjon", price: 2999, link: "https://apple.com", isReserved: false),
                    Wish(name: "Kokebok", description: "Ny italiensk kokebok", price: 349, isReserved: false),
                ],
                ownerID: User.test.id
            ),
            WishList(
                name: "Juleønsker",
                wishes: [
                    Wish(name: "Ullgenser", description: "Str. M, gjerne grå", price: 899, isReserved: false),
                ],
                ownerID: User.test.id
            ),
        ]
        sharedWishLists = WishList.mockShared
    }

    func clearData() {
        isDemo = false
        wishLists = []
        sharedWishLists = []
    }

    /// Henter egne og delte lister. RLS gir begge deler i samme spørring, så
    /// de skilles på eier her i stedet.
    func fetchWishLists(for currentUserID: UUID) async {
        self.currentUserID = currentUserID
        guard !isDemo else { return }
        do {
            let lists: [WishList] = try await supabase
                .from("wish_lists")
                .select("*, wishes(*)")
                .order("created_at")
                .execute()
                .value

            wishLists = lists.filter { $0.ownerID == currentUserID }
            sharedWishLists = lists.filter { $0.ownerID != currentUserID }

            await fetchOwnerNames(for: sharedWishLists)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func refresh() async {
        guard let currentUserID else { return }
        await fetchWishLists(for: currentUserID)
    }

    private func fetchOwnerNames(for lists: [WishList]) async {
        let ownerIDs = Set(lists.map(\.ownerID)).subtracting(ownerNames.keys)
        guard !ownerIDs.isEmpty else { return }

        do {
            let owners: [User] = try await supabase
                .from("profiles")
                .select()
                .in("id", values: ownerIDs.map(\.uuidString))
                .execute()
                .value
            for owner in owners {
                ownerNames[owner.id] = owner.name
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Hvem listen er delt med, sammen med profilene deres.
    func sharedToUsers(for wishListID: WishList.ID) async -> [User] {
        guard !isDemo else { return demoShares[wishListID] ?? [] }

        do {
            let shares: [SharedList] = try await supabase
                .from("shared_lists")
                .select()
                .eq("wish_list_id", value: wishListID)
                .execute()
                .value

            guard !shares.isEmpty else { return [] }

            return try await supabase
                .from("profiles")
                .select()
                .in("id", values: shares.map(\.userID.uuidString))
                .execute()
                .value
        } catch {
            errorMessage = error.localizedDescription
            return []
        }
    }

    func share(_ wishListID: WishList.ID, with user: User) async {
        guard !isDemo else {
            demoShares[wishListID, default: []].append(user)
            return
        }

        do {
            try await supabase
                .from("shared_lists")
                .insert(SharedListPayload(wishListID: wishListID, userID: user.id))
                .execute()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func revokeShare(_ wishListID: WishList.ID, from user: User) async {
        guard !isDemo else {
            demoShares[wishListID]?.removeAll { $0.id == user.id }
            return
        }

        do {
            try await supabase
                .from("shared_lists")
                .delete()
                .eq("wish_list_id", value: wishListID)
                .eq("user_id", value: user.id)
                .execute()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addWishList(name: String, description: String?, ownerID: UUID) async {
        let wishList = WishList(name: name, description: description, ownerID: ownerID)

        guard !isDemo else {
            wishLists.append(wishList)
            return
        }

        do {
            try await supabase
                .from("wish_lists")
                .insert(WishListPayload(wishList))
                .execute()
            await refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteWishList(to wishListID: WishList.ID) async {
        wishLists.removeAll { $0.id == wishListID }
        guard !isDemo else { return }

        do {
            try await supabase
                .from("wish_lists")
                .delete()
                .eq("id", value: wishListID)
                .execute()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addWish(to wishListID: WishList.ID, name: String, description: String, price: Decimal?, link: String?, isReserved: Bool = false) async {
        let wish = Wish(name: name, description: description, price: price, link: link, isReserved: isReserved)

        guard !isDemo else {
            appendLocally(wish, to: wishListID)
            return
        }

        do {
            try await supabase
                .from("wishes")
                .insert(WishPayload(wish, wishListID: wishListID))
                .execute()
            await refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteWish(to wishListID: WishList.ID, _ wish: Wish) async {
        if let index = wishLists.firstIndex(where: { $0.id == wishListID }) {
            wishLists[index].wishes.removeAll { $0.id == wish.id }
        }
        guard !isDemo else { return }

        do {
            try await supabase
                .from("wishes")
                .delete()
                .eq("id", value: wish.id)
                .execute()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func appendLocally(_ wish: Wish, to wishListID: WishList.ID) {
        guard let index = wishLists.firstIndex(where: { $0.id == wishListID }) else { return }
        wishLists[index].wishes.append(wish)
    }
}

// Separate write payloads: the models carry fields that are not columns
// (WishList.wishes) or lack ones the table needs (wish_list_id).
private struct WishListPayload: Encodable {
    let id: UUID
    let name: String
    let description: String?
    let ownerID: UUID

    init(_ wishList: WishList) {
        id = wishList.id
        name = wishList.name
        description = wishList.description
        ownerID = wishList.ownerID
    }

    // created_at is set by the database (default now()).
    enum CodingKeys: String, CodingKey {
        case id, name, description
        case ownerID = "owner_id"
    }
}

private struct SharedListPayload: Encodable {
    let wishListID: UUID
    let userID: UUID

    enum CodingKeys: String, CodingKey {
        case wishListID = "wish_list_id"
        case userID = "user_id"
    }
}

private struct WishPayload: Encodable {
    let id: UUID
    let wishListID: UUID
    let name: String
    let description: String
    let price: Decimal?
    let link: String?
    let isReserved: Bool

    init(_ wish: Wish, wishListID: UUID) {
        id = wish.id
        self.wishListID = wishListID
        name = wish.name
        description = wish.description
        price = wish.price
        link = wish.link
        isReserved = wish.isReserved
    }

    enum CodingKeys: String, CodingKey {
        case id, name, description, price, link
        case wishListID = "wish_list_id"
        case isReserved = "is_reserved"
    }
}
