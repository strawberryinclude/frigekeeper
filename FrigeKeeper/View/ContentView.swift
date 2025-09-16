//
//  ContentView.swift
//  FrigeKeeper
//
//  Created by 岛潮月 on 2025-09-15.
//

import SwiftUI

struct ContentView: View {
//    @EnvironmentObject private var store: InventoryStore
//    @ObservedObject var authVM: AuthViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var inventoryStore: InventoryStore
    @State private var showAdd = false
    @State private var query = ""

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredItems) { item in
                    NavigationLink(value: item) {
                        ItemRow(item: item)
                    }
                }
                .onDelete(perform: inventoryStore.delete)
            }
            .navigationTitle("FrigeKeeper")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showAdd) {
                AddItemView()
                    .presentationDetents([.medium, .large])
            }
            .navigationDestination(for: Item.self) { item in
                ItemDetailView(item: item)
            }
        }
    }

    private var filteredItems: [Item] {
        if query.isEmpty { return inventoryStore.items }
        return inventoryStore.items.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.category.localizedCaseInsensitiveContains(query)
        }
    }
}

/// 行样式
private struct ItemRow: View {
    let item: Item
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(colorFor(storage: item.storage))
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.headline)
                Text("\(item.category) · \(item.quantity.clean) \(item.unit)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(item.expiryDate, style: .date)
                    .font(.subheadline)
                Text(statusText)
                    .font(.caption)
                    .foregroundStyle(statusColor)
            }
        }
        .padding(.vertical, 4)
    }

    private var statusText: String {
        if item.isExpired { return "Expired" }
        if item.isNearExpired() { return "Nearly Expiring" }
        return "Normal"
    }
    private var statusColor: Color {
        if item.isExpired { return .red }
        if item.isNearExpired() { return .orange }
        return .secondary
    }

    private func colorFor(storage: Storage) -> Color {
        switch storage {
        case .fridge:  return .blue
        case .freezer: return .teal
        case .pantry:  return .brown
        }
    }
}

extension Double {
    var clean: String {
        self == floor(self) ? String(format: "%.0f", self) : String(self)
    }
}
