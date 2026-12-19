import SwiftUI

struct BudgetView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var store = SpendStore.shared

    @State private var monthlyText = ""
    @State private var categoryTexts: [String: String] = [:]

    var body: some View {
        NavigationStack {
            Form {
                Section("Monthly limit") {
                    HStack {
                        Text(store.data.budget.currencySymbol)
                            .foregroundStyle(.secondary)
                        TextField("0", text: $monthlyText)
                            .keyboardType(.decimalPad)
                            .font(.body.monospacedDigit())
                    }
                }

                Section("Per-category limits (optional)") {
                    ForEach(SpendingCategory.allCases) { category in
                        HStack {
                            Label(category.rawValue, systemImage: category.iconName)
                                .foregroundStyle(category.tint)
                            Spacer()
                            Text(store.data.budget.currencySymbol)
                                .foregroundStyle(.secondary)
                                .font(.footnote)
                            TextField("0", text: binding(for: category))
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 90)
                                .monospacedDigit()
                        }
                    }
                }
            }
            .navigationTitle("Budgets")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
            .onAppear(perform: load)
        }
    }

    private func binding(for category: SpendingCategory) -> Binding<String> {
        Binding(
            get: { categoryTexts[category.rawValue] ?? "" },
            set: { categoryTexts[category.rawValue] = $0 }
        )
    }

    private func load() {
        let budget = store.data.budget
        monthlyText = budget.monthlyLimit > 0 ? "\(budget.monthlyLimit)" : ""
        for category in SpendingCategory.allCases {
            let value = budget.limit(for: category)
            if value > 0 { categoryTexts[category.rawValue] = "\(value)" }
        }
    }

    private func save() {
        var budget = store.data.budget
        budget.monthlyLimit = Decimal(string: monthlyText.replacingOccurrences(of: ",", with: ".")) ?? 0
        for category in SpendingCategory.allCases {
            let text = categoryTexts[category.rawValue] ?? ""
            budget.setLimit(Decimal(string: text.replacingOccurrences(of: ",", with: ".")) ?? 0, for: category)
        }
        store.updateBudget(budget)
        dismiss()
    }
}
