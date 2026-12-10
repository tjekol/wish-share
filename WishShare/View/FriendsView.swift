//
//  FriendsView.swift
//  WishShare
//

import SwiftUI

struct FriendsView: View {
    @EnvironmentObject private var controller: AddFriendsController
    @State private var isPresentingAddFriends = false

    var body: some View {
        NavigationStack {
            List {
                if controller.friends.isEmpty {
                    ContentUnavailableView(
                        "Ingen venner enda",
                        systemImage: "person.2",
                        description: Text("Legg til venner for å dele ønskeliste")
                    )
                } else {
                    ForEach(controller.friends) { friend in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(friend.name)
                                .font(.headline)
                            Text("@\(friend.username)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .fontDesign(.serif)
            .navigationTitle("Venner")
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
