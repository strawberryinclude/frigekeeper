//
//  ItemDetailView.swift
//  FrigeKeeper
//
//  Created by 岛潮月 on 2025-09-15.
//

import SwiftUI

struct ItemDetailView: View {
    @EnvironmentObject public var store: InventoryStore
    @State var item: Item

    var body: some View {
        Form {
            Section("Name and Category") {
                TextField("Name", text: $item.name)
                TextField("Category", text: $item.category)
            }
            Section("Quantity") {
                Stepper("Quantity：\(item.quantity.clean)", value: $item.quantity, in: 1...999, step: 1)
                TextField("unit", text: $item.unit)
            }
            Section("Save and Date") {
                Picker("Save", selection: $item.storage) {
                    ForEach(Storage.allCases) { s in Text(s.rawValue).tag(s) }
                }
                DatePicker("Buying date", selection: $item.purchaseDate, displayedComponents: .date)
                Toggle("Already opened", isOn: Binding(get: { item.openedAt != nil }, set: { $0 ? (item.openedAt = item.openedAt ?? .now) : (item.openedAt = nil) }))
                if item.openedAt != nil {
                    DatePicker("Open date", selection: Binding($item.openedAt)!, displayedComponents: .date)
                }
                DatePicker("Expiry date（Can edit）", selection: $item.expiryDate, displayedComponents: .date)
                Button("Update") {
                    item.expiryDate = ExpiryEngine.suggestedExpiry(category: item.category, storage: item.storage, purchaseDate: item.purchaseDate, openedAt: item.openedAt)
                }
            }

            Section {
                Button("Save") { store.update(item) }
                    .buttonStyle(.borderedProminent)
            }
        }
        .navigationTitle(item.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

