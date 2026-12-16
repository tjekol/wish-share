//
//  WishFormView.swift
//  WishShare
//

import SwiftUI

/// One form for both creating and editing a wish. `editingWish` decides which:
/// nil means a new wish, otherwise the fields start out filled with its values.
struct WishFormView: View {
    @ObservedObject var controller: WishListController
    let wishListID: WishList.ID
    private let editingWish: Wish?
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var description: String
    @State private var priceText: String
    @State private var link: String

    init(controller: WishListController, wishListID: WishList.ID, editing wish: Wish? = nil) {
        self.controller = controller
        self.wishListID = wishListID
        self.editingWish = wish
        _name = State(initialValue: wish?.name ?? "")
        _description = State(initialValue: wish?.description ?? "")
        // Formatted with the current locale, since the field is parsed with it
        // too — otherwise a decimal price would come back unparseable in nb.
        _priceText = State(initialValue: wish?.price.map { $0.formatted(.number.grouping(.never)) } ?? "")
        _link = State(initialValue: wish?.link ?? "")
    }

    private var isEditing: Bool { editingWish != nil }

    var body: some View {
        VStack(spacing: 16) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    fieldSection(title: "Link") {
                        TextField("Lim inn lenke til ønske", text: $link)
                    }

                    fieldSection(title: "Navn") {
                        TextField("Navn på ønske", text: $name)
                    }

                    fieldSection(title: "Notat") {
                        TextField("Legg inn detaljer, f.eks. farge, størrelse...", text: $description, axis: .vertical)
                            .lineLimit(3...6)
                    }

                    fieldSection(title: "Pris") {
                        TextField("100", text: $priceText)
                            .keyboardType(.decimalPad)
                            .onChange(of: priceText) { _, newValue in
                                let filtered = newValue.filter { $0.isNumber || $0 == "," || $0 == "." }
                                if filtered != newValue {
                                    priceText = filtered
                                }
                            }
                    }
                }
                .padding()
            }

            Button {
                save()
                dismiss()
            } label: {
                Text(isEditing ? "Lagre endringer" : "Legg til ønske")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.tint, in: RoundedRectangle(cornerRadius: 16))
            }
            .disabled(name.isEmpty)
            .padding(.horizontal)
            .padding(.bottom)
        }
        .navigationTitle(isEditing ? "Endre ønske" : "Legg til ønske")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func save() {
        let price = Decimal(string: priceText, locale: .current)
        let link = link.isEmpty ? nil : link

        Task {
            if let editingWish {
                await controller.updateWish(
                    to: wishListID, editingWish,
                    name: name, description: description, price: price, link: link
                )
            } else {
                await controller.addWish(
                    to: wishListID,
                    name: name, description: description, price: price, link: link
                )
            }
        }
    }

    @ViewBuilder
    private func fieldSection(title: LocalizedStringKey, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .textCase(.uppercase)
                .foregroundStyle(.secondary)

            content()
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

#Preview("Nytt ønske") {
    let controller = WishListController(demoData: true)
    return NavigationStack {
        WishFormView(controller: controller, wishListID: controller.wishLists[0].id)
    }
}

#Preview("Endre ønske") {
    let controller = WishListController(demoData: true)
    return NavigationStack {
        WishFormView(
            controller: controller,
            wishListID: controller.wishLists[0].id,
            editing: controller.wishLists[0].wishes[0]
        )
    }
}
