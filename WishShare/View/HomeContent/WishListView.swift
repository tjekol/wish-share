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
            WishRow(wish: wish)
        }
        .buttonStyle(.plain)
        .listRowInsets(EdgeInsets(top: 3, leading: 16, bottom: 3, trailing: 16))
        .swipeActions(edge: .trailing) {
            // Kun eieren kan slette; RLS avviser det uansett.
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

#Preview {
    let controller = WishListController(demoData: true)
    let friends = AddFriendsController()
    friends.loadDemoData()
    return NavigationStack {
        WishListView(wishList: controller.wishLists[0], controller: controller)
    }
    .environmentObject(AuthController())
    .environmentObject(friends)
}
