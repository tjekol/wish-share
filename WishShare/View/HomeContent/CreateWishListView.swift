//
//  CreateWishList.swift
//  WishShare
//

import SwiftUI

struct CreateWishListView: View {
    @ObservedObject var controller: WishListController
    @EnvironmentObject private var authController: AuthController
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var description: String = ""

    var body: some View {
        VStack(spacing: 16) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    fieldSection(title: "Ønskeliste navn") {
                        TextField("Bursdagsønsker🎂", text: $title)
                    }
                    fieldSection(title: "Beskrivelse (valgfritt)") {
                        TextField("Hva er ønskelisten til?", text: $description, axis: .vertical)
                            .lineLimit(3...6)
                    }
                }
                .padding()
            }

            Button {
                Task {
                    await controller.addWishList(
                        name: title,
                        description: description.isEmpty ? nil : description,
                        ownerID: authController.currentUserID
                    )
                }
                dismiss()
            } label: {
                Text("Lag ønskeliste")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.tint, in: RoundedRectangle(cornerRadius: 16))
            }
            .disabled(title.isEmpty)
            .padding(.horizontal)
            .padding(.bottom)
        }
        .navigationTitle("Lag ønskeliste")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func fieldSection(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.subheadline)
                .foregroundStyle(.secondary)
            

            content()
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

#Preview {
    NavigationStack {
        CreateWishListView(controller: WishListController())
    }
    .environmentObject(AuthController())
}
