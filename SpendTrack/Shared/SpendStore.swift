import Foundation
import Observation
import WidgetKit

/// Shared data store. Lives in an App Group container so the app and the
/// widget extension both read and write the same transactions and budget.
@Observable
final class SpendStore {
    static let shared = SpendStore()

    private static let appGroupID = "group.com.spendtrack.shared"
    private static let storeFilename = "spendtrack-store.json"

    private(set) var data: StoreData

    private init() {
        data = Self.load()
    }

    // MARK: - Computed values (current month)

    var monthTransactions: [Transaction] {
        let calendar = Calendar.current
        let now = Date()
        return data.transactions
            .filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
            .sorted { $0.date > $1.date }
    }

    var monthSpent: Decimal {
        monthTransactions.reduce(Decimal(0)) { $0 + $1.amount }
    }

    var monthLimit: Decimal { data.budget.monthlyLimit }

    var monthRemaining: Decimal { monthLimit - monthSpent }

    func spent(for category: SpendingCategory) -> Decimal {
        monthTransactions
            .filter { $0.category == category }
            .reduce(Decimal(0)) { $0 + $1.amount }
    }

    var topCategories: [CategorySpend] {
        let grouped = Dictionary(grouping: monthTransactions, by: \.category)
        return grouped
            .map { entry in
                CategorySpend(category: entry.key, amount: entry.value.reduce(Decimal(0)) { $0 + $1.amount })
            }
            .sorted { $0.amount > $1.amount }
    }

    // MARK: - Mutations

    func add(_ transaction: Transaction) {
        data.transactions.append(transaction)
        persist()
    }

    func remove(_ transaction: Transaction) {
        data.transactions.removeAll { $0.id == transaction.id }
        persist()
    }

    func updateBudget(_ budget: Budget) {
        data.budget = budget
        persist()
    }

    // MARK: - Persistence

    private static func storeURL() -> URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: appGroupID)?
            .appendingPathComponent(storeFilename)
    }

    private static func load() -> StoreData {
        guard let url = storeURL(),
              let raw = try? Data(contentsOf: url) else {
            return StoreData()
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let decoded = try? decoder.decode(StoreData.self, from: raw) else {
            return StoreData()
        }
        return decoded
    }

    private func persist() {
        guard let url = Self.storeURL() else { return }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        if let encoded = try? encoder.encode(data) {
            try? encoded.write(to: url, options: .atomic)
        }
        // Push the latest numbers to the widget immediately.
        WidgetCenter.shared.reloadAllTimelines()
    }
}
