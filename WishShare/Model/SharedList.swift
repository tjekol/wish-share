//
//  SharedList.swift
//  WishShare
//

import Foundation

/// Én rad per (ønskeliste, mottaker). Opprettes av eieren ved vennedeling.
struct SharedList: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var wishListID: UUID
    var userID: UUID
    var createdAt: Date = .now

    enum CodingKeys: String, CodingKey {
        case id
        case wishListID = "wish_list_id"
        case userID = "user_id"
        case createdAt = "created_at"
    }
}
