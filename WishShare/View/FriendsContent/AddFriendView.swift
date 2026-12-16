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
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(user.name)
                        .font(.headline)
                    Text("@\(user.username)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                relationshipControl(for: user)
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
            await controller.fetchFriends(for: authController.currentUserID)
        }
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Søk etter venner")
        .navigationTitle("Legg til venner")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func relationshipControl(for user: User) -> some View {
        switch controller.relationship(with: user) {
        case .none:
            Button("Legg til") {
                Task { await controller.sendRequest(to: user, from: authController.currentUserID) }
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)

        case .requestSent:
            Button("Avbryt") {
                guard let requestID = controller.sentRequestID(to: user) else { return }
                Task {
                    await controller.removeFriendRow(requestID, currentUserID: authController.currentUserID)
                }
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .tint(.secondary)

        case .requestReceived:
            Label("Svar venneforespørsel", systemImage: "")
                .font(.footnote)
                .foregroundStyle(.secondary)

        case .friends:
            Label("Venner", systemImage: "checkmark")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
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
