//
//  WishListRow.swift
//  WishShare
//

import SwiftUI

struct WishListRow: View {
    let wishList: WishList

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(wishList.name)
                .font(.title3)
                .fontDesign(.serif)

            if let description = wishList.description {
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    WishListRow(wishList: WishListController(demoData: true).wishLists[0])
        .padding()
}
