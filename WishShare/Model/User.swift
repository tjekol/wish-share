//
//  User.swift
//  WishShare
//

import Foundation

struct User: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var username: String
    var name: String
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, username, name
        case createdAt = "created_at"
    }
}

extension User {
    // Temporary user until real sign-in is in place. Fixed id so wishlists
    // created in one session keep the same owner on the next launch.
    static let test = User(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
        username: "demo",
        name: "Demo",
        createdAt: .now
    )

    // Mock friends until friends are fetched from Supabase.
    static let ingrid = User(
        id: UUID(uuidString: "00000000-0000-0000-0000-0000000000a1")!,
        username: "ingridsol",
        name: "Ingrid Solberg",
        createdAt: .now
    )

    static let mathias = User(
        id: UUID(uuidString: "00000000-0000-0000-0000-0000000000a2")!,
        username: "mathiasb",
        name: "Mathias Berg",
        createdAt: .now
    )
    
    static let sofie = User(
        id: UUID(uuidString: "00000000-0000-0000-0000-0000000000a3")!,
        username: "sofieh",
        name: "Sofie Haugen",
        createdAt: .now
    )

    static let mockFriends: [User] = [ingrid, mathias]

    // Searchable mock users in demo. Outside demo they come from `profiles`.
    static let mockSearchable: [User] = [
        ingrid,
        mathias,
        sofie,
        User(username: "jonasl", name: "Jonas Lie", createdAt: .now),
        User(username: "amaliar", name: "Amalie Ruud", createdAt: .now),
        User(username: "martin.aas", name: "Martin Aas", createdAt: .now),
    ]
}
