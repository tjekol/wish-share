//
//  WishList.swift
//  WishShare
//

import Foundation

struct WishList: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var name: String
    var description: String?
    var createdAt: Date = .now
    var wishes: [Wish] = []
    var ownerID: UUID

    enum CodingKeys: String, CodingKey {
        case id, name, description, wishes
        case createdAt = "created_at"
        case ownerID = "owner_id"
    }
}
