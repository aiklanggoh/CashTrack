import SwiftUI

struct CategoryBreakdownView: View {
    @State private var store = SpendStore.shared
    private var currency: String { store.data.budget.currencySymbol }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By category")
                .font(.headline)

            if store.topCategories.isEmpty {
                Text("No spending this month yet.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(store.topCategories) { item in
                    HStack(spacing: 12) {
                        Image(systemName: item.category.iconName)
                            .font(.body)
                            .foregroundStyle(item.category.tint)
                            .frame(width: 26, height: 26)
                            .background(item.category.tint.opacity(0.15))
                            .clipShape(Circle())

                        Text(item.category.rawValue)
                            .font(.subheadline)

                        Spacer()

                        Text(Money.format(item.amount, currency: currency))
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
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
