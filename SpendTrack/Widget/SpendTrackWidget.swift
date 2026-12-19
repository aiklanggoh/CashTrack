import WidgetKit
import SwiftUI

// MARK: - Timeline entry

struct BudgetEntry: TimelineEntry {
    let date: Date
    let spent: Decimal
    let limit: Decimal
    let currency: String
    let topCategories: [CategorySpend]
}

// MARK: - Provider

struct BudgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> BudgetEntry {
        BudgetEntry(
            date: Date(),
            spent: 420.50,
            limit: 1500,
            currency: "RM",
            topCategories: [
                CategorySpend(category: .food, amount: 180),
                CategorySpend(category: .transport, amount: 95),
                CategorySpend(category: .shopping, amount: 60)
            ]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (BudgetEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BudgetEntry>) -> Void) {
        let entry = currentEntry()
        // Refresh when the new month starts, or every 30 minutes as a safety net.
        let next = Calendar.current.nextDate(
            after: Date(),
            matching: DateComponents(day: 1, hour: 0, minute: 1),
            matchingPolicy: .nextTime
        ) ?? Date().addingTimeInterval(1800)
        let timeline = Timeline(entries: [entry], policy: .after(next))
        completion(timeline)
    }

    private func currentEntry() -> BudgetEntry {
        let store = SpendStore.shared
        return BudgetEntry(
            date: Date(),
            spent: store.monthSpent,
            limit: store.monthLimit,
            currency: store.data.budget.currencySymbol,
            topCategories: store.topCategories
        )
    }
}

// MARK: - Widget

struct SpendTrackWidget: Widget {
    let kind = "SpendTrackWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BudgetProvider()) { entry in
            SpendTrackWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    Color(.systemBackground)
                }
        }
        .configurationDisplayName("SpendTrack")
        .description("Track card spending against your monthly budget.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Views

struct SpendTrackWidgetView: View {
    let entry: BudgetEntry
    @Environment(\.widgetFamily) private var family

    private var progress: Double { Money.percent(entry.spent, of: entry.limit) }
    private var remaining: Decimal { entry.limit - entry.spent }

    var body: some View {
        switch family {
        case .systemSmall: small
        case .systemMedium: medium
        case .systemLarge: large
        default: small
        }
    }

    // MARK: Small

    private var small: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                ProgressRing(progress: progress, size: 56, lineWidth: 7,
                             ringColor: progress >= 1 ? .red : .accentColor)
                    .overlay {
                        Text("\(Int((progress * 100).rounded()))%")
                            .font(.caption2.monospacedDigit().weight(.semibold))
                            .foregroundStyle(progress >= 1 ? .red : .primary)
                    }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Spent")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(Money.format(entry.spent, currency: entry.currency))
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
            Divider()
            Text(entry.limit > 0 ? "\(Money.format(remaining, currency: entry.currency)) left" : "No budget set")
                .font(.caption.monospacedDigit())
                .foregroundStyle(remaining >= 0 ? .green : .red)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(4)
    }

    // MARK: Medium

    private var medium: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Spent this month")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(Money.format(entry.spent, currency: entry.currency))
                    .font(.title2.bold().monospacedDigit())
                Text(entry.limit > 0
                     ? "\(Money.format(remaining, currency: entry.currency)) of \(Money.format(entry.limit, currency: entry.currency)) left"
                     : "No budget set")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(remaining >= 0 ? .green : .red)
            }
            Spacer()
            ProgressRing(progress: progress, size: 84, lineWidth: 10,
                         ringColor: progress >= 1 ? .red : .accentColor)
                .overlay {
                    Text("\(Int((progress * 100).rounded()))%")
                        .font(.footnote.monospacedDigit().weight(.semibold))
                        .foregroundStyle(progress >= 1 ? .red : .primary)
                }
        }
        .padding(4)
    }

    // MARK: Large

    private var large: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Spent this month")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(Money.format(entry.spent, currency: entry.currency))
                        .font(.title.bold().monospacedDigit())
                }
                Spacer()
                ProgressRing(progress: progress, size: 76, lineWidth: 8,
                             ringColor: progress >= 1 ? .red : .accentColor)
                    .overlay {
                        Text("\(Int((progress * 100).rounded()))%")
                            .font(.caption.monospacedDigit().weight(.semibold))
                            .foregroundStyle(progress >= 1 ? .red : .primary)
                    }
            }

            if entry.limit > 0 {
                Label {
                    Text("\(Money.format(remaining, currency: entry.currency)) remaining")
                } icon: {
                    Image(systemName: remaining >= 0 ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                }
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(remaining >= 0 ? .green : .red)
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Text("Top categories")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if entry.topCategories.isEmpty {
                    Text("No spending yet this month.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(entry.topCategories.prefix(4)) { item in
                        HStack(spacing: 8) {
                            Image(systemName: item.category.iconName)
                                .font(.caption)
                                .foregroundStyle(item.category.tint)
                                .frame(width: 20, height: 20)
                                .background(item.category.tint.opacity(0.15))
                                .clipShape(Circle())
                            Text(item.category.rawValue)
                                .font(.subheadline)
                            Spacer()
                            Text(Money.format(item.amount, currency: entry.currency))
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .padding(4)
    }
}
