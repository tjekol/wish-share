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
    @Published var incomingRequests: [FriendRequest] = []
    @Published var outgoingRequests: [FriendRequest] = []
    @Published var userList: [User] = []
    @Published var errorMessage: String?

    private var isDemo = false
    private var friendRows: [Friend] = []

    func loadDemoData() {
        isDemo = true
        userList = User.mockSearchable
        friends = [User.ingrid]
        incomingRequests = [
            FriendRequest(
                friend: Friend(senderID: User.sofie.id, receiverID: User.test.id),
                user: .sofie
            )
        ]
        outgoingRequests = []
    }

    func clearData() {
        isDemo = false
        friends = []
        incomingRequests = []
        outgoingRequests = []
        userList = []
        friendRows = []
    }

    /// Registered users. Supabase does not expose `auth.users`, so these come
    /// from the `profiles` table. Demo uses mock users instead.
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

    /// Fetches friends and requests. RLS only returns rows the user is party to.
    func fetchFriends(for currentUserID: UUID) async {
        guard !isDemo else { return }
        do {
            friendRows = try await supabase
                .from("friends")
                .select()
                .execute()
                .value

            let otherIDs = friendRows.map { $0.otherPartyID(from: currentUserID) }
            let profiles = try await fetchProfiles(ids: otherIDs)

            friends = friendRows
                .filter { $0.status == .accepted }
                .compactMap { profiles[$0.otherPartyID(from: currentUserID)] }

            incomingRequests = friendRows
                .filter { $0.status == .pending && $0.receiverID == currentUserID }
                .compactMap { friend in
                    profiles[friend.senderID].map { FriendRequest(friend: friend, user: $0) }
                }

            outgoingRequests = friendRows
                .filter { $0.status == .pending && $0.senderID == currentUserID }
                .compactMap { friend in
                    profiles[friend.receiverID].map { FriendRequest(friend: friend, user: $0) }
                }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Id of a sent request that has not been answered yet, if there is one.
    func sentRequestID(to user: User) -> UUID? {
        outgoingRequests.first { $0.user.id == user.id }?.id
    }

    func relationship(with user: User) -> Friend.Relationship {
        if friends.contains(where: { $0.id == user.id }) { return .friends }
        if incomingRequests.contains(where: { $0.user.id == user.id }) { return .requestReceived }
        if outgoingRequests.contains(where: { $0.user.id == user.id }) { return .requestSent }
        return .none
    }

    func sendRequest(to user: User, from currentUserID: UUID) async {
        let friend = Friend(senderID: currentUserID, receiverID: user.id)

        guard !isDemo else {
            outgoingRequests.append(FriendRequest(friend: friend, user: user))
            return
        }

        do {
            try await supabase
                .from("friends")
                .insert(FriendPayload(friend))
                .execute()
            await fetchFriends(for: currentUserID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func accept(_ request: FriendRequest, currentUserID: UUID) async {
        guard !isDemo else {
            incomingRequests.removeAll { $0.id == request.id }
            friends.append(request.user)
            return
        }

        do {
            try await supabase
                .from("friends")
                .update(["status": Friend.Status.accepted.rawValue])
                .eq("id", value: request.friend.id)
                .execute()
            await fetchFriends(for: currentUserID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Declining and unfriending are the same operation: the row is deleted.
    func removeFriendRow(_ friendID: UUID, currentUserID: UUID) async {
        guard !isDemo else {
            incomingRequests.removeAll { $0.id == friendID }
            outgoingRequests.removeAll { $0.id == friendID }
            return
        }

        do {
            try await supabase
                .from("friends")
                .delete()
                .eq("id", value: friendID)
                .execute()
            await fetchFriends(for: currentUserID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func removeFriend(_ user: User, currentUserID: UUID) async {
        guard !isDemo else {
            friends.removeAll { $0.id == user.id }
            return
        }

        guard let row = friendRows.first(where: {
            $0.status == .accepted && $0.otherPartyID(from: currentUserID) == user.id
        }) else { return }

        await removeFriendRow(row.id, currentUserID: currentUserID)
    }

    private func fetchProfiles(ids: [UUID]) async throws -> [UUID: User] {
        guard !ids.isEmpty else { return [:] }
        let users: [User] = try await supabase
            .from("profiles")
            .select()
            .in("id", values: ids.map(\.uuidString))
            .execute()
            .value
        return Dictionary(uniqueKeysWithValues: users.map { ($0.id, $0) })
    }
}

// `status` and `created_at` are set by the database.
private struct FriendPayload: Encodable {
    let id: UUID
    let senderID: UUID
    let receiverID: UUID

    init(_ friend: Friend) {
        id = friend.id
        senderID = friend.senderID
        receiverID = friend.receiverID
    }

    enum CodingKeys: String, CodingKey {
        case id
        case senderID = "sender_id"
        case receiverID = "receiver_id"
    }
}
