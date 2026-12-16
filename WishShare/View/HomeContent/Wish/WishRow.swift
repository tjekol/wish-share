//
//  WishRow.swift
//  WishShare
//
//  Created by Thea Jenny Kolnes on 12/10/2026.
//

import SwiftUI

struct WishRow: View {
    let wish: Wish
    /// Who holds the reservation. Never passed on the owner's own lists.
    /// Name of whoever reserved it. Nil when it is free, or when you reserved
    /// it yourself and `reservedByYou` says so instead.
    var reservedBy: String?
    var reservedByYou: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(wish.name)
                    .font(.headline)

                if let price = wish.price {
                    Text(price, format: .currency(code: "NOK"))
                        .font(.subheadline)
                        .foregroundStyle(Color.accentColor)
                }

                if !wish.description.isEmpty {
                    Text(wish.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Separate strings rather than interpolating "deg", so both
                // translate naturally.
                if reservedByYou {
                    Label("Reservert av deg", systemImage: "gift.fill")
                        .font(.footnote)
                        .foregroundStyle(Color.accentColor)
                        .padding(.top, 2)
                } else if let reservedBy {
                    Label("Reservert av \(reservedBy)", systemImage: "gift.fill")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 2)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    VStack {
        WishRow(wish: Wish(name: "HiLo", description: "Kortspill", price: 275, isReserved: false))
        WishRow(
            wish: Wish(name: "Votter", description: "Beige", price: 120, isReserved: true),
            reservedBy: "Ingrid Solberg"
        )
        WishRow(
            wish: Wish(name: "Kaffekvern", description: "Gjerne manuell", price: 749, isReserved: true),
            reservedByYou: true
        )
    }
    .padding()
}
