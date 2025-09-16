//
//  AddItemView.swift
//  FrigeKeeper
//
//  Created by 岛潮月 on 2025-09-15.
//

import SwiftUI

struct AddItemView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: InventoryStore

    @State private var name = ""
    @State private var category = "Vegetable"
    @State private var quantity: Double = 1
    @State private var unit = "st"
    @State private var storage: Storage = .fridge
    @State private var purchaseDate = Date()
    @State private var opened = false
    @State private var openedAt = Date()

    let categories = ["Vegetable", "Fruit", "Meat", "Seafood", "Milk", "Delicatessen", "Oil", "Others"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Name（such as cumcumber）", text: $name)
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self, content: Text.init)
                    }
                    HStack {
                        Stepper("Quantity：\(quantity.clean)", value: $quantity, in: 1...999, step: 1)
                        TextField("st", text: $unit)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                    }
                    Picker("Save", selection: $storage) {
                        ForEach(Storage.allCases) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }
                }

                Section("Date") {
                    DatePicker("Buying date", selection: $purchaseDate, displayedComponents: .date)
                    Toggle("Already opened", isOn: $opened)
                    if opened {
                        DatePicker("Open date", selection: $openedAt, displayedComponents: .date)
                    }
                }

                Section {
                    Button("Add") { add() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .navigationTitle("Add food")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func add() {
        store.add(name: name, category: category, quantity: quantity, unit: unit, storage: storage, purchaseDate: purchaseDate, openedAt: opened ? openedAt : nil)
        dismiss()
    }
}

