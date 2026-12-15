//
//  WishListRow.swift
//  WishShare
//

import SwiftUI

struct WishListRow: View {
    let wishList: WishList
    /// Navn på den som laget listen. Utelates for egne lister.
    var ownerName: String?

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

            if let ownerName {
                Label(ownerName, systemImage: "person.crop.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    VStack {
        WishListRow(wishList: WishListController(demoData: true).wishLists[0])
        WishListRow(wishList: WishList.mockShared[0], ownerName: User.ingrid.name)
    }
    .padding()
}
