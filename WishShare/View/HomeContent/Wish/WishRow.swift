//
//  WishRow.swift
//  WishShare
//
//  Created by Thea Jenny Kolnes on 12/10/2026.
//

import SwiftUI

struct WishRow: View {
    let wish: Wish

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
        WishRow(wish: Wish(name: "Votter", description: "Beige", price: 120, isReserved: true))
    }
    .padding()
}
