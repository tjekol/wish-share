//
//  AddFriendView.swift
//  WishShare
//

import SwiftUI

struct AddFriendView: View {
    @ObservedObject var controller: AddFriendsController
    @EnvironmentObject private var authController: AuthController
    @State private var searchText: String = ""

    /// Alle andre registrerte brukere – innlogget bruker vises ikke.
    private var availableUsers: [User] {
        controller.userList.filter { $0.id != authController.currentUserID }
    }

    private var filteredUsers: [User] {
        guard !searchText.isEmpty else { return availableUsers }
        return availableUsers.filter {
            $0.username.localizedCaseInsensitiveContains(searchText)
                || $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        List(filteredUsers) { user in
            VStack(alignment: .leading, spacing: 2) {
                Text(user.name)
                    .font(.headline)
                Text("@\(user.username)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .overlay {
            if availableUsers.isEmpty {
                ContentUnavailableView(
                    "Ingen brukere",
                    systemImage: "person.2",
                    description: Text("Fant ingen registrerte brukere å søke blant.")
                )
            }
        }
        .task {
            await controller.fetchUsers()
        }
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Søk etter venner")
        .navigationTitle("Legg til venner")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    let controller = AddFriendsController()
    controller.loadDemoData()
    return NavigationStack {
        AddFriendView(controller: controller)
    }
    .environmentObject(AuthController())
}
