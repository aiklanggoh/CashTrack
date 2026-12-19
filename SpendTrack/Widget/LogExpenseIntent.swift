import AppIntents
import WidgetKit

/// App Intent: lets a Shortcut (or the Action button) log a card expense,
/// so the widget updates instantly without opening the app.
struct LogExpenseIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Card Expense"
    static var description = IntentDescription("Add a card purchase to SpendTrack and update the widget.")

    static var openAppWhenRun: Bool = false

    @Parameter(title: "Amount", description: "How much you spent, e.g. 12.50")
    var amount: Double

    @Parameter(title: "Category", description: "What the purchase was for")
    var category: SpendingCategory

    @Parameter(title: "Note", description: "Optional description")
    var note: String?

    init() {}

    init(amount: Double, category: SpendingCategory, note: String? = nil) {
        self.amount = amount
        self.category = category
        self.note = note
    }

    func perform() async throws -> some IntentResult {
        guard amount > 0 else {
            throw IntentError.invalidAmount
        }
        let store = SpendStore.shared
        let transaction = Transaction(
            amount: Decimal(amount),
            category: category,
            note: note ?? ""
        )
        store.add(transaction)
        return .result()
    }

    enum IntentError: Error {
        case invalidAmount
    }
}

extension SpendingCategory: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Spending Category"

    static var caseDisplayRepresentations: [SpendingCategory: DisplayRepresentation] = [
        .food: "Food",
        .transport: "Transport",
        .shopping: "Shopping",
        .bills: "Bills",
        .entertainment: "Entertainment",
        .health: "Health",
        .travel: "Travel",
        .other: "Other"
    ]
}
