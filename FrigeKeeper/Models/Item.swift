//
//  Models.swift
//  FrigeKeeper
//
//  Created by 岛潮月 on 2025-09-15.
//

import Foundation

/// 储存位置
enum Storage: String, CaseIterable, Codable, Identifiable {
    case fridge   = "refrigeration"
    case freezer  = "frozen"
    case pantry   = "room temperature"
    var id: String { rawValue }
}

/// 食材/商品
struct Item: Identifiable, Codable, Equatable, Hashable {
    var id: UUID = UUID()
    var name: String
    var category: String
    var quantity: Double
    var unit: String
    var storage: Storage
    var purchaseDate: Date
    var openedAt: Date?
    /// 建议到期日（由规则计算，但也允许用户改）
    var expiryDate: Date

    /// 是否临期（默认 2 天）
    func isNearExpired(now: Date = .now, thresholdDays: Int = 2) -> Bool {
        let remaining = Calendar.current.dateComponents([.day], from: now.startOfDay, to: expiryDate.startOfDay).day ?? .max
        return remaining >= 0 && remaining <= thresholdDays
    }

    var isExpired: Bool { Date() >= expiryDate }
}

extension Date {
    var startOfDay: Date { Calendar.current.startOfDay(for: self) }
}

/// 简易“保质期规则引擎”
enum ExpiryEngine {
    /// 非严谨，仅做 MVP：类别 × 储存位置
    static func suggestedExpiry(category: String, storage: Storage, purchaseDate: Date, openedAt: Date?) -> Date {
        // 基础天数（可改成读取 JSON 规则表）
        let base: Int = {
            switch category.lowercased() {
            case let s where s.contains("Vegetable"): return 5
            case let s where s.contains("Fruit"): return 7
            case let s where s.contains("Meat"):   return 3
            case let s where s.contains("Milk"):   return 6
            case let s where s.contains("Delicatessen"): return 3
            default: return 7
            }
        }()

        let storageFactor: Double = {
            switch storage {
            case .fridge:  return 1.0
            case .freezer: return 15.0
            case .pantry:  return 0.8
            }
        }()

        let openedFactor: Double = (openedAt == nil) ? 1.0 : 0.8

        let days = max(1, Int(Double(base) * storageFactor * openedFactor))
        return Calendar.current.date(byAdding: .day, value: days, to: purchaseDate) ?? purchaseDate
    }
}
