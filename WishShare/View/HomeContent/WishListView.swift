//
//  WishListView.swift
//  WishShare
//

import SwiftUI

struct WishListView: View {
    let wishListID: WishList.ID
    @ObservedObject var controller: WishListController
    @EnvironmentObject private var authController: AuthController
    @State private var isPresentingCreateWish = false
    @State private var isPresentingShare = false
    @State private var selectedWish: Wish?
    @Environment(\.dismiss) private var dismiss

    private var wishList: WishList {
        controller.wishList(id: wishListID) ?? WishList(name: "", ownerID: User.test.id)
    }

    private var isOwned: Bool {
        controller.isOwned(wishListID)
    }

    /// The owner sees every wish together; others get reserved ones separately.
    private var availableWishes: [Wish] {
        isOwned ? wishList.wishes : wishList.wishes.filter { !$0.isReserved }
    }

    private var reservedWishes: [Wish] {
        isOwned ? [] : wishList.wishes.filter(\.isReserved)
    }

    @ViewBuilder
    private func wishButton(_ wish: Wish) -> some View {
        Button {
            selectedWish = wish
        } label: {
            WishRow(
                wish: wish,
                reservedBy: controller.reserverName(for: wish),
                reservedByYou: controller.isReservedByCurrentUser(wish)
            )
        }
        .buttonStyle(.plain)
        .listRowInsets(EdgeInsets(top: 3, leading: 16, bottom: 3, trailing: 16))
        .swipeActions(edge: .trailing) {
            // Only the owner can delete; RLS rejects it anyway.
            if isOwned {
                Button(role: .destructive) {
                    Task { await controller.deleteWish(to: wishListID, wish) }
                } label: {
                    Label("Slett", systemImage: "trash")
                }
            }
        }
    }

    init(wishList: WishList, controller: WishListController) {
        self.wishListID = wishList.id
        self.controller = controller
    }

    var body: some View {
        List {
            Section {
                WishListHeader(
                    wishList: wishList,
                    ownerName: isOwned ? authController.currentUser?.name : controller.ownerName(for: wishList),
                    isShared: !isOwned,
                    onShare: isOwned ? { isPresentingShare = true } : nil,
                    onAddWish: isOwned ? { isPresentingCreateWish = true } : nil
                )
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section {
                if wishList.wishes.isEmpty {
                    ContentUnavailableView(
                        "Ingen ønsker enda",
                        systemImage: "gift",
                        description: Text(
                            isOwned
                                ? "Legg til et ønske for å komme i gang."
                                : "Denne listen har ingen ønsker enda."
                        )
                    )
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                } else {
                    ForEach(availableWishes) { wish in
                        wishButton(wish)
                    }
                }
            }
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            .fontDesign(.serif)

            // The owner must not see what has been reserved, so this group is
            // shown only to the people the list is shared with.
            if !reservedWishes.isEmpty {
                Section("Reserverte ønsker") {
                    ForEach(reservedWishes) { wish in
                        wishButton(wish)
                    }
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .fontDesign(.serif)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(wishList.name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $isPresentingCreateWish) {
            CreateWishView(controller: controller, wishListID: wishListID)
        }
        .navigationDestination(isPresented: $isPresentingShare) {
            ShareWishListView(wishList: wishList, controller: controller)
        }
        .sheet(item: $selectedWish) { wish in
            WishView(controller: controller, wishListID: wishListID, wish: wish)
        }
        .toolbar {
            if isOwned {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button(role: .destructive) {
                            Task { await controller.deleteWishList(to: wishListID) }
                            dismiss()
                        } label: {
                            Label("Slett liste", systemImage: "trash")
                        }
                    } label: {
                        Label("Mer", systemImage: "ellipsis")
                    }
                }
            }
        }
    }
}

// Preview fixtures. The view reads its list back out of the controller, so a
// fixture has to be put into the right array: `wishLists` makes it look owned,
// `sharedWishLists` makes it someone else's.
private extension WishList {
    static let previewOwn = WishList(
        name: "Bursdagsønsker 🎂",
        description: "Fyller 30 i mars, feirer med middag hjemme.",
        wishes: [
            Wish(name: "AirPods Pro", description: "Med aktiv støyreduksjon", price: 2999, link: "https://apple.com"),
            Wish(name: "Kokebok", description: "Ny italiensk kokebok", price: 349),
            Wish(name: "Votter", description: "Beige", price: 249),
        ],
        ownerID: User.test.id
    )

    /// Two reserved wishes, so the "Reserverte ønsker" group and the
    /// "Reservert av ..." label both show up.
    static let previewShared = WishList(
        name: "Juleønsker",
        description: "Alt er småting, ingenting er et krav!",
        wishes: [
            Wish(name: "Pizzastål", description: "Til ovn", price: 899, link: "https://www.jernia.no"),
            Wish(name: "Kaffekvern", description: "Gjerne manuell", price: 749),
            Wish(name: "Løpesko", description: "Str. 38, helst nøytrale", price: 1599,
                 isReserved: true, reservedBy: User.mathias.id),
            Wish(name: "Ullgenser", description: "Str. M, gjerne grå", price: 899,
                 isReserved: true, reservedBy: User.sofie.id),
        ],
        ownerID: User.ingrid.id
    )
}

@MainActor
private func previewControllers(owned: Bool) -> (WishListController, AddFriendsController) {
    let controller = WishListController(demoData: true)
    controller.wishLists = owned ? [.previewOwn] : []
    controller.sharedWishLists = owned ? [] : [.previewShared]

    let friends = AddFriendsController()
    friends.loadDemoData()
    return (controller, friends)
}

#Preview("Egen liste") {
    let (controller, friends) = previewControllers(owned: true)
    return NavigationStack {
        WishListView(wishList: controller.wishLists[0], controller: controller)
    }
    .environmentObject(AuthController())
    .environmentObject(friends)
}

#Preview("Delt med deg") {
    let (controller, friends) = previewControllers(owned: false)
    return NavigationStack {
        WishListView(wishList: controller.sharedWishLists[0], controller: controller)
    }
    .environmentObject(AuthController())
    .environmentObject(friends)
}

#Preview("Delt – tom liste") {
    let controller = WishListController(demoData: true)
    controller.wishLists = []
    controller.sharedWishLists = [WishList(name: "Bryllupsliste", ownerID: User.ingrid.id)]

    let friends = AddFriendsController()
    friends.loadDemoData()
    return NavigationStack {
        WishListView(wishList: controller.sharedWishLists[0], controller: controller)
    }
    .environmentObject(AuthController())
    .environmentObject(friends)
}
