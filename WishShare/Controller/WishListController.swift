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
    // TODO: Hentes fra Supabase når deling er implementert. Kun mockdata i demo.
    @Published var sharedWishLists: [WishList] = []
    @Published var errorMessage: String?

    private var isDemo = false

    /// Ønskelisten med denne id-en, enten den er egen eller delt.
    func wishList(id: WishList.ID) -> WishList? {
        wishLists.first { $0.id == id } ?? sharedWishLists.first { $0.id == id }
    }

    /// Egne lister kan slettes, men ikke reserveres fra.
    func isOwned(_ wishListID: WishList.ID) -> Bool {
        wishLists.contains { $0.id == wishListID }
    }

    // TODO: Slå opp i ekte brukere når deling hentes fra Supabase.
    func ownerName(for wishList: WishList) -> String? {
        User.mockFriends.first { $0.id == wishList.ownerID }?.name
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

    func fetchWishLists() async {
        guard !isDemo else { return }
        do {
            wishLists = try await supabase
                .from("wish_lists")
                .select("*, wishes(*)")
                .order("created_at")
                .execute()
                .value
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
            await fetchWishLists()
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
            await fetchWishLists()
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

// Egne payloads for skriving: modellene inneholder felter som ikke finnes
// som kolonner (WishList.wishes) eller mangler felter som trengs (wish_list_id).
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

    // created_at settes av databasen (default now()).
    enum CodingKeys: String, CodingKey {
        case id, name, description
        case ownerID = "owner_id"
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
