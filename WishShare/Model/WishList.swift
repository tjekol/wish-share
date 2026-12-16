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

extension WishList {
    // Mock data until sharing is fetched from Supabase.
    static let mockShared: [WishList] = [
        WishList(
            name: "Bursdagsønsker",
            description: "Fyller 30 i mars!",
            wishes: [
                Wish(name: "Pizzastål", description: "Til ovn", price: 899, link: "https://www.jernia.no", isReserved: false),
                Wish(name: "Løpesko", description: "Str. 38, helst nøytrale", price: 1599, isReserved: true),
                Wish(name: "Kaffekvern", description: "Gjerne manuell", price: 749, isReserved: false),
            ],
            ownerID: User.ingrid.id
        ),
        WishList(
            name: "Juleønsker",
            wishes: [
                Wish(name: "Brettspill", description: "Noe for fire spillere", price: 499, isReserved: false),
                Wish(name: "Ullsokker", description: "Str. 44", price: 249, isReserved: false),
            ],
            ownerID: User.mathias.id
        ),
    ]
}
