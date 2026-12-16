//
//  ShareWishListView.swift
//  WishShare
//

import SwiftUI

struct ShareWishListView: View {
    let wishList: WishList
    @ObservedObject var controller: WishListController
    @EnvironmentObject private var friendsController: AddFriendsController
    @EnvironmentObject private var authController: AuthController

    @State private var sharedWith: [User] = []

    /// Friends who do not have access yet.
    private var available: [User] {
        friendsController.friends.filter { friend in
            !sharedWith.contains { $0.id == friend.id }
        }
    }

    var body: some View {
        List {
            // The whole section disappears once every friend has access; with no
            // friends at all the empty state is still worth showing.
            if friendsController.friends.isEmpty {
                Section("Venner") {
                    ContentUnavailableView(
                        "Ingen venner enda",
                        systemImage: "person.2",
                        description: Text("Legg til venner for å dele ønskelisten.")
                    )
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                    .listRowInsets(EdgeInsets(top: 3, leading: 16, bottom: 3, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            } else if !available.isEmpty {
                Section("Venner") {
                    ForEach(available) { friend in
                        userCard(friend) {
                            Button("Del") {
                                Task {
                                    await controller.share(wishList.id, with: friend)
                                    await reload()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .buttonBorderShape(.capsule)
                        }
                        .listRowInsets(EdgeInsets(top: 3, leading: 16, bottom: 3, trailing: 16))
                    }
                }
            }

            Section("Delt med") {
                if sharedWith.isEmpty {
                    ContentUnavailableView(
                        "Ikke delt enda",
                        systemImage: "lock",
                        description: Text("Bare du kan se denne ønskelisten.")
                    )
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                    .listRowInsets(EdgeInsets(top: 3, leading: 16, bottom: 3, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(sharedWith) { friend in
                        userCard(friend) {
                            Button("Fjern") {
                                Task {
                                    await controller.revokeShare(wishList.id, from: friend)
                                    await reload()
                                }
                            }
                            .buttonStyle(.bordered)
                            .buttonBorderShape(.capsule)
                            .tint(.secondary)
                        }
                        .listRowInsets(EdgeInsets(top: 3, leading: 16, bottom: 3, trailing: 16))
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .fontDesign(.serif)
        .navigationTitle("Del «\(wishList.name)»")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await friendsController.fetchFriends(for: authController.currentUserID)
            await reload()
        }
    }

    private func reload() async {
        sharedWith = await controller.sharedToUsers(for: wishList.id)
    }

    /// Same card styling as in FriendsView.
    private func userCard<Actions: View>(
        _ user: User,
        @ViewBuilder actions: () -> Actions
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(user.name)
                    .font(.headline)
                Text("@\(user.username)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            actions()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }
}

#Preview {
    let controller = WishListController(demoData: true)
    let friends = AddFriendsController()
    friends.loadDemoData()
    return NavigationStack {
        ShareWishListView(wishList: controller.wishLists[0], controller: controller)
    }
    .environmentObject(friends)
    .environmentObject(AuthController())
}
