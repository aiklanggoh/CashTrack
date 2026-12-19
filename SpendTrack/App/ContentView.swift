import SwiftUI

struct ContentView: View {
    @State private var store = SpendStore.shared
    @State private var showAddSheet = false
    @State private var showBudgetSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    SummaryCard()
                        .padding(.horizontal)

                    CategoryBreakdownView()
                        .padding(.horizontal)

                    TransactionListView()
                        .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("SpendTrack")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showBudgetSheet = true
                    } label: {
                        Label("Budgets", systemImage: "target")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddTransactionView()
            }
            .sheet(isPresented: $showBudgetSheet) {
                BudgetView()
            }
        }
        .tint(.accentColor)
    }
}

#Preview {
    ContentView()
}
