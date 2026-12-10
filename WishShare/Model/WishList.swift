//
//  WishList.swift
//  WishShare
//

import Foundation

struct WishList: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var name: String
    var eventDate: Date
    var wishes: [Wish] = []
    var ownerID: UUID

    enum CodingKeys: String, CodingKey {
        case id, name, wishes
        case eventDate = "event_date"
        case ownerID = "owner_id"
    }
}
