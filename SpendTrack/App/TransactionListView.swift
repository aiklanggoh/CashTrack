import SwiftUI

struct TransactionListView: View {
    @State private var store = SpendStore.shared
    private var currency: String { store.data.budget.currencySymbol }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This month")
                .font(.headline)

            if store.monthTransactions.isEmpty {
                Text("No transactions yet. Tap + to add your first card purchase.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(store.monthTransactions) { transaction in
                    HStack(spacing: 12) {
                        Image(systemName: transaction.category.iconName)
                            .font(.body)
                            .foregroundStyle(transaction.category.tint)
                            .frame(width: 34, height: 34)
                            .background(transaction.category.tint.opacity(0.15))
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            Text(transaction.note.isEmpty ? transaction.category.rawValue : transaction.note)
                                .font(.subheadline.weight(.medium))
                            Text(transaction.date, format: .dateTime.month(.abbreviated).day().hour().minute())
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text("-" + Money.format(transaction.amount, currency: currency))
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                    .contextMenu {
                        Button(role: .destructive) {
                            store.remove(transaction)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
