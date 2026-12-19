import SwiftUI

struct SummaryCard: View {
    @State private var store = SpendStore.shared

    private var currency: String { store.data.budget.currencySymbol }
    private var progress: Double { Money.percent(store.monthSpent, of: store.monthLimit) }

    var body: some View {
        HStack(spacing: 18) {
            ProgressRing(progress: progress, size: 96, lineWidth: 11,
                         ringColor: progress >= 1 ? .red : .accentColor)
                .overlay {
                    Text("\(Int((progress * 100).rounded()))%")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(progress >= 1 ? .red : .primary)
                }

            VStack(alignment: .leading, spacing: 6) {
                Text("Spent this month")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(Money.format(store.monthSpent, currency: currency))
                    .font(.title.bold().monospacedDigit())

                if store.monthLimit > 0 {
                    Label {
                        Text("\(Money.format(store.monthRemaining, currency: currency)) left")
                            .font(.subheadline)
                    } icon: {
                        Image(systemName: store.monthRemaining >= 0 ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    }
                    .foregroundStyle(store.monthRemaining >= 0 ? .green : .red)
                    .font(.subheadline)
                }

                Text("of \(Money.format(store.monthLimit, currency: currency)) budget")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
