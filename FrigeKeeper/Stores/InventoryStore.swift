//
//  InventoryStore.swift
//  FrigeKeeper
//
//  Created by 岛潮月 on 2025-09-15.
//

import Foundation

@MainActor
final class InventoryStore: ObservableObject {
    @Published private(set) var items: [Item] = []

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return dir.appendingPathComponent("inventory.json")
    }()

    init() {
        Task { await load() }
        // 默认示例数据（首次没有文件时）
        if items.isEmpty {
            let sample = Item(name: "Cucumber", category: "Vegetable", quantity: 2, unit: "st",
                              storage: .fridge, purchaseDate: .now,
                              openedAt: nil,
                              expiryDate: ExpiryEngine.suggestedExpiry(category: "Vegetable", storage: .fridge, purchaseDate: .now, openedAt: nil))
            items = [sample]
            Task { await save() }
        }
    }

    func add(name: String, category: String, quantity: Double, unit: String, storage: Storage, purchaseDate: Date, openedAt: Date?) {
        let expiry = ExpiryEngine.suggestedExpiry(category: category, storage: storage, purchaseDate: purchaseDate, openedAt: openedAt)
        let item = Item(name: name, category: category, quantity: quantity, unit: unit, storage: storage, purchaseDate: purchaseDate, openedAt: openedAt, expiryDate: expiry)
        items.insert(item, at: 0)
        Task { await save() }
    }

    func update(_ item: Item) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[idx] = item
        Task { await save() }
    }

    func delete(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        Task { await save() }
    }

    // MARK: - Persistence
    func load() async {
        do {
            let data = try Data(contentsOf: fileURL)
            let decoded = try JSONDecoder().decode([Item].self, from: data)
            self.items = decoded
        } catch {
            // 首次运行或解析失败时忽略
        }
    }

    func save() async {
        do {
            let data = try JSONEncoder().encode(items)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            print("Fail to save: \(error)")
        }
    }
}

