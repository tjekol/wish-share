//
//  WishListHeader.swift
//  WishShare
//

import SwiftUI

struct WishListHeader: View {
    let wishList: WishList
    var ownerName: String?
    /// Styrer om eieren presenteres som «Delt av …» eller bare med navn.
    var isShared: Bool = false
    /// Begge utelates for lister man ikke eier.
    var onShare: (() -> Void)?
    var onAddWish: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(wishList.name)
                .font(.title)
                .fontDesign(.serif)
                .foregroundStyle(.primary)

            if let description = wishList.description {
                Text(description)
                    .font(.subheadline)
                    .fontDesign(.serif)
                    .foregroundStyle(.secondary)
            }
            
            if let ownerName {
                Text(isShared ? "Delt av \(ownerName)" : ownerName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 12) {
                if let onShare {
                    Button(action: onShare) {
                        Label("Del liste", systemImage: "square.and.arrow.up")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 20)
                    .foregroundStyle(.primary)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemGroupedBackground)))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color(.separator)))
                }

                if let onAddWish {
                    Button(action: onAddWish) {
                        Label("Legg til ønske", systemImage: "plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 20)
                    .foregroundStyle(.white)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.accentColor))
                }
            }
            .padding(.top)
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color(.systemGroupedBackground))
    }
}

// Mockdata for forhåndsvisning: dekker tilfellene som påvirker avstandene.
private extension WishList {
    static let previewFull = WishList(
        name: "30-årsdagen min 🎂",
        description: "Fyller 30 i mars, og feirer med middag hjemme. Ingenting er et krav!",
        ownerID: User.test.id
    )

    static let previewShort = WishList(
        name: "Juleønsker",
        ownerID: User.test.id
    )

    static let previewLong = WishList(
        name: "Ønsker til innflyttingsfest i den nye leiligheten på Grünerløkka",
        description: "Vi har det meste fra før, så dette er mest småting til kjøkkenet. Alt i listen er ting vi kommer til å bruke mye, og det går helt fint å gå sammen om noe.",
        ownerID: User.ingrid.id
    )
}

#Preview("Egen liste") {
    WishListHeader(
        wishList: .previewFull,
        ownerName: "Ola Nordmann",
        onShare: {},
        onAddWish: {}
    )
}

#Preview("Delt med deg") {
    WishListHeader(
        wishList: .previewFull,
        ownerName: "Ingrid Solberg",
        isShared: true
    )
}

#Preview("Alle varianter") {
    ScrollView {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                label("Egen liste – alt fylt ut")
                WishListHeader(
                    wishList: .previewFull,
                    ownerName: "Ola Nordmann",
                    onShare: {},
                    onAddWish: {}
                )

                label("Egen liste – uten beskrivelse")
                WishListHeader(
                    wishList: .previewShort,
                    ownerName: "Ola Nordmann",
                    onShare: {},
                    onAddWish: {}
                )

                label("Delt – lang tittel og beskrivelse")
                WishListHeader(
                    wishList: .previewLong,
                    ownerName: "Ingrid Solberg",
                    isShared: true
                )

                label("Delt – kun navn")
                WishListHeader(
                    wishList: .previewShort,
                    ownerName: "Mathias Berg",
                    isShared: true
                )

                label("Uten eiernavn (laster fortsatt)")
                WishListHeader(
                    wishList: .previewFull,
                    onShare: {},
                    onAddWish: {}
                )
            }
        }
    }
    .background(Color(.systemGroupedBackground))
}

@ViewBuilder
private func label(_ text: String) -> some View {
    Text(text.uppercased())
        .font(.caption2)
        .foregroundStyle(.tertiary)
        .padding(.horizontal)
        .padding(.top, 24)
        .padding(.bottom, 4)
}
