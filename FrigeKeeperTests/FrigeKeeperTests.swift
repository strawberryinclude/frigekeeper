//
//  FrigeKeeperTests.swift
//  FrigeKeeperTests
//
//  Created by 岛潮月 on 2025-09-15.
//

import XCTest
@testable import FrigeKeeper

final class FrigeKeeperTests: XCTestCase {

    func testExpiryEngineFridgeVegetable() {
        let purchase = ISO8601DateFormatter().date(from: "2025-01-01T00:00:00Z")!
        let d = ExpiryEngine.suggestedExpiry(category: "蔬菜", storage: .fridge, purchaseDate: purchase, openedAt: nil)
        // 蔬菜冷藏默认 5 天（见规则），允许 ±1 天误差（时区/日历差异）
        let days = Calendar.current.dateComponents([.day], from: purchase, to: d).day ?? 0
        XCTAssertTrue((4...6).contains(days))
    }

    func testNearExpired() {
        let now = Date()
        let item = Item(name: "牛奶", category: "乳制品", quantity: 1, unit: "盒", storage: .fridge, purchaseDate: now, openedAt: nil, expiryDate: Calendar.current.date(byAdding: .day, value: 1, to: now)!)
        XCTAssertTrue(item.isNearExpired(now: now))
    }
}

