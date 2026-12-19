import Foundation
import SwiftUI

// MARK: - Money formatting

enum Money {
    static func format(_ value: Decimal, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.groupingSeparator = ","
        let text = formatter.string(from: value as NSDecimalNumber) ?? "0.00"
        return "\(currency) \(text)"
    }

    /// Progress of `spent` against `limit`, as a Double in 0...1+.
    static func percent(_ spent: Decimal, of limit: Decimal) -> Double {
        guard limit > 0 else { return 0 }
        return Double(truncating: (spent / limit) as NSDecimalNumber)
    }
}

// MARK: - Category

enum SpendingCategory: String, Codable, CaseIterable, Identifiable {
    case food = "Food"
    case transport = "Transport"
    case shopping = "Shopping"
    case bills = "Bills"
    case entertainment = "Entertainment"
    case health = "Health"
    case travel = "Travel"
    case other = "Other"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .shopping: return "bag.fill"
        case .bills: return "doc.text.fill"
        case .entertainment: return "film.fill"
        case .health: return "cross.case.fill"
        case .travel: return "airplane"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .food: return Color(hex: 0xFF9F43)
        case .transport: return Color(hex: 0x4A9DFF)
        case .shopping: return Color(hex: 0xE85D75)
        case .bills: return Color(hex: 0x9B6BFF)
        case .entertainment: return Color(hex: 0x2EC4B6)
        case .health: return Color(hex: 0x5EC26A)
        case .travel: return Color(hex: 0xF0B429)
        case .other: return Color(hex: 0x8A94A6)
        }
    }
}

// MARK: - Models

struct Transaction: Codable, Identifiable, Hashable {
    let id: UUID
    var amount: Decimal
    var category: SpendingCategory
    var note: String
    var date: Date

    init(id: UUID = UUID(),
         amount: Decimal,
         category: SpendingCategory,
         note: String = "",
         date: Date = Date()) {
        self.id = id
        self.amount = amount
        self.category = category
        self.note = note
        self.date = date
    }
}

struct Budget: Codable {
    var monthlyLimit: Decimal = 0
    var categoryLimits: [String: Decimal] = [:]
    var currencySymbol: String = "RM"

    func limit(for category: SpendingCategory) -> Decimal {
        categoryLimits[category.rawValue] ?? 0
    }

    mutating func setLimit(_ value: Decimal, for category: SpendingCategory) {
        categoryLimits[category.rawValue] = value
    }
}

struct StoreData: Codable {
    var transactions: [Transaction] = []
    var budget: Budget = Budget()
}

struct CategorySpend: Identifiable, Hashable {
    let category: SpendingCategory
    let amount: Decimal
    var id: String { category.rawValue }
}

// MARK: - Color helper

extension Color {
    init(hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0
        )
    }
}
