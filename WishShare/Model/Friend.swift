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

    /// Den andre parten i vennskapet, sett fra en gitt bruker.
    func otherPartyID(from userID: UUID) -> UUID {
        senderID == userID ? receiverID : senderID
    }
}

/// En forespørsel koblet sammen med profilen til den andre parten.
struct FriendRequest: Identifiable, Hashable {
    let friend: Friend
    let user: User

    var id: UUID { friend.id }
}

extension Friend {
    /// Forholdet mellom innlogget bruker og en annen bruker.
    enum Relationship: Hashable {
        case none
        case requestSent
        case requestReceived
        case friends
    }
}
