//
//  Friend.swift
//  WishShare
//

import Foundation

struct Friend: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var senderID: UUID
    var receiverID: UUID
    var status: Status = .pending
    var createdAt: Date = .now

    enum Status: String, Codable, Hashable {
        case pending
        case accepted
    }

    enum CodingKeys: String, CodingKey {
        case id, status
        case senderID = "sender_id"
        case receiverID = "receiver_id"
        case createdAt = "created_at"
    }

    /// The other party in the friendship, seen from a given user.
    func otherPartyID(from userID: UUID) -> UUID {
        senderID == userID ? receiverID : senderID
    }
}

/// A request paired with the other party's profile.
struct FriendRequest: Identifiable, Hashable {
    let friend: Friend
    let user: User

    var id: UUID { friend.id }
}

extension Friend {
    /// The relationship between the signed-in user and another user.
    enum Relationship: Hashable {
        case none
        case requestSent
        case requestReceived
        case friends
    }
}
