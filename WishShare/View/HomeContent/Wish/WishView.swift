//
//  WishView.swift
//  WishShare
//
//  Created by Thea Jenny Kolnes on 12/10/2026.
//

import SwiftUI

struct WishView: View {
    @ObservedObject var controller: WishListController
    let wishListID: WishList.ID
    private let initialWish: Wish
    @State private var isPresentingEdit = false
    @Environment(\.dismiss) private var dismiss

    init(controller: WishListController, wishListID: WishList.ID, wish: Wish) {
        self.controller = controller
        self.wishListID = wishListID
        self.initialWish = wish
    }

    /// Read back from the controller so an edit shows up here straight away.
    /// Falls back to the value we were handed if the wish is gone.
    private var wish: Wish {
        controller.wish(id: initialWish.id, in: wishListID) ?? initialWish
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading) {
                    Text(wish.name)
                        .font(.title)
                        .fontDesign(.serif)
                    if let price = wish.price {
                        Text(price.formatted())
                            .font(.title3)
                            .fontDesign(.serif)
                            .foregroundStyle(.accent)

                    }
                }
                Divider()
                VStack(alignment: .leading) {
                    Text("Notat")
                        .font(.caption)
                        .textCase(.uppercase)
                    Text(wish.description)
                        .font(.body)
                }
                Divider()
                if let link = wish.link, let url = URL(string: link) {
                    // The frame belongs on the label: putting it on the Link
                    // widens the button but its style still centres the text.
                    Link(destination: url) {
                        Text(link)
                            .lineLimit(2)
                            .truncationMode(.tail)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                Spacer()
                // You only reserve wishes on other people's lists, not your own.
                if !controller.isOwned(wishListID) {
                    if controller.isReservedByCurrentUser(wish) {
                        Button {
                            Task { await controller.unreserve(wish) }
                            dismiss()
                        } label: {
                            Label("Angre reservasjon", systemImage: "arrow.uturn.backward")
                        }
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color(.separator)))
                    } else if wish.isReserved {
                        // Someone else got there first; only they can undo it.
                        Label(
                            controller.reserverName(for: wish).map { "Reservert av \($0)" } ?? "Allerede reservert",
                            systemImage: "gift.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                    } else {
                        Button {
                            Task { await controller.reserve(wish) }
                            dismiss()
                        } label: {
                            Label("Reserver ønske", systemImage: "gift")
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.tint, in: RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding()
            .backgroundStyle(Color(.secondarySystemBackground))
            .navigationDestination(isPresented: $isPresentingEdit) {
                WishFormView(controller: controller, wishListID: wishListID, editing: wish)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Label("Gå tilbake", systemImage: "xmark.circle")
                    }
                }
                // Endring og sletting hører til eieren av listen.
                if controller.isOwned(wishListID) {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            isPresentingEdit = true
                        } label: {
                            Label("Endre ønske", systemImage: "pencil")
                        }
                    }
                    ToolbarItem(placement: .destructiveAction) {
                        Button(role: .destructive) {
                            Task { await controller.deleteWish(to: wishListID, wish) }
                            dismiss()
                        } label: {
                            Label("Slett ønske", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    let controller = WishListController(demoData: true)
    WishView(
        controller: controller,
        wishListID: controller.wishLists[0].id,
        wish: controller.wishLists[0].wishes[0]
    )
}
