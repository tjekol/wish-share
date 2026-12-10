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
    // Midlertidig bruker frem til ekte innlogging er på plass. Fast id slik at
    // ønskelister laget i én økt fortsatt har samme eier ved neste oppstart.
    static let test = User(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
        username: "demo",
        name: "Demo",
        createdAt: .now
    )

    // Mockvenner frem til venner hentes fra Supabase.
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

    static let mockFriends: [User] = [ingrid, mathias]

    // Søkbare mockbrukere i demo. Utenfor demo hentes de fra `profiles` i Supabase.
    static let mockSearchable: [User] = [
        ingrid,
        mathias,
        User(username: "hkolnes", name: "Henriette Kolnes", createdAt: .now),
        User(username: "kassa05", name: "Kasper Sand", createdAt: .now),
        User(username: "kolken40", name: "Kenneth Olsen", createdAt: .now),
        User(username: "sofieh", name: "Sofie Haugen", createdAt: .now),
        User(username: "jonasl", name: "Jonas Lie", createdAt: .now),
        User(username: "amaliar", name: "Amalie Ruud", createdAt: .now),
    ]
}
