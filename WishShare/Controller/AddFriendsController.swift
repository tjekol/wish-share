//
//  AddFriendsController.swift
//  WishShare
//

import Combine
import Foundation
import PostgREST
import Supabase

@MainActor
final class AddFriendsController: ObservableObject {
    @Published var friends: [User] = []
    @Published var userList: [User] = []
    @Published var errorMessage: String?

    private var isDemo = false

    func loadDemoData() {
        isDemo = true
        friends = User.mockFriends
        userList = User.mockSearchable
    }

    func clearData() {
        isDemo = false
        friends = []
        userList = []
    }

    /// Registrerte brukere. Supabase eksponerer ikke `auth.users`, så disse
    /// hentes fra `profiles`-tabellen. I demo brukes mockbrukere i stedet.
    func fetchUsers() async {
        guard !isDemo else { return }
        do {
            userList = try await supabase
                .from("profiles")
                .select()
                .order("name")
                .execute()
                .value
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
