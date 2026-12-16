//
//  Wish.swift
//  WishShare
//

import Foundation

struct Wish: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var name: String
    var description: String
    var price: Decimal?
    var link: String?
    var isReserved: Bool = false
    /// Who reserved it. Never fetched for your own lists, so the owner's app
    /// has no reservation data to leak.
    var reservedBy: UUID?

    enum CodingKeys: String, CodingKey {
        case id, name, description, price, link
        case isReserved = "is_reserved"
        case reservedBy = "reserved_by"
    }

    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        price: Decimal? = nil,
        link: String? = nil,
        isReserved: Bool = false,
        reservedBy: UUID? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.link = link
        self.isReserved = isReserved
        self.reservedBy = reservedBy
    }

    /// The reservation columns are left out of the owner's query, so decoding
    /// has to tolerate them being absent rather than throw on a missing key.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decode(String.self, forKey: .description)
        price = try container.decodeIfPresent(Decimal.self, forKey: .price)
        link = try container.decodeIfPresent(String.self, forKey: .link)
        isReserved = try container.decodeIfPresent(Bool.self, forKey: .isReserved) ?? false
        reservedBy = try container.decodeIfPresent(UUID.self, forKey: .reservedBy)
    }
}
