//
//  FriendsView.swift
//  WishShare
//

import SwiftUI

struct FriendsView: View {
    @EnvironmentObject private var controller: AddFriendsController
    @EnvironmentObject private var authController: AuthController
    @State private var isPresentingAddFriends = false

    var body: some View {
        NavigationStack {
            List {
                if !controller.incomingRequests.isEmpty {
                    Section("Forespørsler") {
                        ForEach(controller.incomingRequests) { request in
                            friendCard(request.user) {
                                Button("Avslå") {
                                    Task {
                                        await controller.removeFriendRow(request.id, currentUserID: authController.currentUserID)
                                    }
                                }
                                .buttonStyle(.bordered)
                                .buttonBorderShape(.capsule)

                                Button("Godta") {
                                    Task {
                                        await controller.accept(request, currentUserID: authController.currentUserID)
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                .buttonBorderShape(.capsule)
                            }
                            .listRowInsets(EdgeInsets(top: 3, leading: 16, bottom: 3, trailing: 16))
                        }
                    }
                }

                Section("Venner") {
                    if controller.friends.isEmpty {
                        ContentUnavailableView(
                            "Ingen venner enda",
                            systemImage: "person.2",
                            description: Text("Legg til venner for å dele ønskeliste")
                        )
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                        .listRowInsets(EdgeInsets(top: 3, leading: 16, bottom: 3, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(controller.friends) { friend in
                            friendCard(friend)
                                .listRowInsets(EdgeInsets(top: 3, leading: 16, bottom: 3, trailing: 16))
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        Task {
                                            await controller.removeFriend(friend, currentUserID: authController.currentUserID)
                                        }
                                    } label: {
                                        Label("Fjern", systemImage: "person.badge.minus")
                                    }
                                }
                        }
                    }
                }

                if !controller.outgoingRequests.isEmpty {
                    Section("Sendte forespørsler") {
                        ForEach(controller.outgoingRequests) { request in
                            friendCard(request.user) {
                                Button("Avbryt") {
                                    Task {
                                        await controller.removeFriendRow(request.id, currentUserID: authController.currentUserID)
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
            .listRowSeparator(.hidden)
            .fontDesign(.serif)
            .navigationTitle("Venner")
            .task {
                await controller.fetchFriends(for: authController.currentUserID)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isPresentingAddFriends = true
                    } label: {
                        Label("Legg til venn", systemImage: "plus")
                    }
                }
            }
            .navigationDestination(isPresented: $isPresentingAddFriends) {
                AddFriendView(controller: controller)
            }
        }
    }

    /// Same card styling as the wishlists on the home screen.
    private func friendCard<Actions: View>(
        _ user: User,
        @ViewBuilder actions: () -> Actions = { EmptyView() }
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
    FriendsView()
        .environmentObject({
            let controller = AddFriendsController()
            controller.loadDemoData()
            return controller
        }())
        .environmentObject(AuthController())
}
