import SwiftUI
import Observation

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var store = SpendStore.shared

    @State private var amountText = ""
    @State private var category: SpendingCategory = .food
    @State private var note = ""
    @State private var date = Date()

    private var amount: Decimal? {
        Decimal(string: amountText.replacingOccurrences(of: ",", with: "."))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    HStack {
                        Text(store.data.budget.currencySymbol)
                            .foregroundStyle(.secondary)
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.title2.monospacedDigit())
                    }
                }

                Section("Details") {
                    Picker("Category", selection: $category) {
                        ForEach(SpendingCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.iconName)
                                .tag(category)
                        }
                    }

                    TextField("Note (optional)", text: $note)

                    DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }
            }
            .navigationTitle("Add transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(amount == nil || amount! <= 0)
                }
            }
        }
    }

    private func save() {
        guard let amount, amount > 0 else { return }
        store.add(Transaction(amount: amount, category: category, note: note, date: date))
        dismiss()
    }
}
