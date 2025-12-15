//
//  InterestOverviewView.swift
//  InterestTracker
//
//  Created by Admin on 12/6/25.
//

import SwiftUI

struct InterestOverviewView: View {
    @ObservedObject var viewModel: InterestListViewModel

    private var totalAmount: Double { viewModel.entries.reduce(0) { $0 + $1.amount } }
    private var totalInterest: Double { viewModel.entries.reduce(0) { $0 + $1.interest } }
    private var averageROI: Double {
        guard !viewModel.entries.isEmpty else { return 0 }
        let sum = viewModel.entries.reduce(0) { $0 + $1.roi }
        return sum / Double(viewModel.entries.count)
    }
    private var entriesCount: Int { viewModel.entries.count }

    private let columns = [GridItem(.adaptive(minimum: 160), spacing: 16, alignment: .top)]

    private func dueAmount(for entry: InterestEntry) -> Double {
        entry.amount * entry.roi * 0.01 * Double(entry.timePeriod.months)
    }

    private func nextDueDate(for entry: InterestEntry, from date: Date = Date(), calendar: Calendar = .current) -> Date {
        var due = entry.startDate
        if due >= date { return due }
        while due < date {
            guard let next = calendar.date(byAdding: .month, value: entry.timePeriod.months, to: due) else { break }
            due = next
        }
        return due
    }

    private func isInCurrentMonth(_ date: Date, calendar: Calendar = .current) -> Bool {
        let now = Date()
        let dComp = calendar.dateComponents([.year, .month], from: date)
        let nComp = calendar.dateComponents([.year, .month], from: now)
        return dComp.year == nComp.year && dComp.month == nComp.month
    }

    private var orderedPeriods: [TimePeriod] { [.monthly, .quarterly, .halfYearly, .yearly] }

    private func periodAnchorDate(for entry: InterestEntry, calendar: Calendar = .current) -> Date {
        // The anchor is the later of startDate or lastPaid (if exists)
        max(entry.startDate, entry.lastPaid ?? entry.startDate)
    }

    private func nextPeriodDate(from anchor: Date, months: Int, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .month, value: months, to: anchor) ?? anchor
    }

    private func isDateInCurrentMonth(_ date: Date, calendar: Calendar = .current) -> Bool {
        let now = Date()
        let d = calendar.dateComponents([.year, .month], from: date)
        let n = calendar.dateComponents([.year, .month], from: now)
        return d.year == n.year && d.month == n.month
    }

    private func statusForThisMonth(entry: InterestEntry, calendar: Calendar = .current) -> (isDue: Bool, isPaid: Bool, amount: Double) {
        // Determine the next period after lastPaid/startDate
        let anchor = periodAnchorDate(for: entry, calendar: calendar)
        let next = nextPeriodDate(from: anchor, months: entry.timePeriod.months, calendar: calendar)
        let inThisMonth = isDateInCurrentMonth(next, calendar: calendar)
        let amount = entry.interest
        if inThisMonth {
            // If the anchor is in the current month and paid flag is true, count as paid this month.
            // Otherwise, due this month.
            if let last = entry.lastPaid, isDateInCurrentMonth(last, calendar: calendar) {
                return (isDue: false, isPaid: true, amount: amount)
            } else if entry.paid, let paidDate = entry.paidDate, isDateInCurrentMonth(paidDate, calendar: calendar) {
                return (isDue: false, isPaid: true, amount: amount)
            } else {
                return (isDue: true, isPaid: false, amount: amount)
            }
        }
        return (isDue: false, isPaid: false, amount: 0)
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                OverviewTile(
                    title: "Total Amount",
                    value: "₹" + String(format: "%.0f", totalAmount),
                    systemImage: "creditcard.fill",
                    tint: .blue
                )
                OverviewTile(
                    title: "Total Interest",
                    value: "₹" + String(format: "%.0f", totalInterest),
                    systemImage: "banknote.fill",
                    tint: .green
                )
            }
            .padding(16)

            // Per-TimePeriod sections
            VStack(alignment: .leading, spacing: 8) {
                ForEach(orderedPeriods, id: \.rawValue) { period in
                    let periodEntries = viewModel.entries.filter { $0.timePeriod == period }
                    if !periodEntries.isEmpty {
                        // Section header
                        Text(period.rawValue)
                            .font(.headline)
                            .padding(.horizontal, 16)

                        // Simplified: totals based purely on the `paid` flag for entries in this period
                        let totalInterestForPeriod = periodEntries.reduce(0) { $0 + $1.interest }
                        let paidThisMonth = periodEntries.filter { $0.paid }.reduce(0) { $0 + $1.interest }
                        let dueThisMonth = periodEntries.filter { !$0.paid }.reduce(0) { $0 + $1.interest }

                        // Grid for this period
                        LazyVGrid(columns: columns, spacing: 16) {
                            OverviewTile(
                                title: "Total Interest",
                                value: "₹" + String(format: "%.0f", totalInterestForPeriod),
                                systemImage: "banknote.fill",
                                tint: .orange
                            )

                            // Two aggregate tiles (paid and due)
                            OverviewTile(
                                title: "Paid This Month",
                                value: "₹" + String(format: "%.0f", paidThisMonth),
                                systemImage: "checkmark.circle.fill",
                                tint: .green
                            )

                            OverviewTile(
                                title: "Due This Month",
                                value: "₹" + String(format: "%.0f", dueThisMonth),
                                systemImage: "calendar",
                                tint: .teal
                            )

                            // Tappable tiles: one per entry (next due only)
                            ForEach(periodEntries, id: \.id) { entry in
                                let dueDate = nextDueDate(for: entry)
                                let monthStr = dueDate.formatted(.dateTime.month(.abbreviated))
                                let amountStr = "₹" + String(format: "%.0f", dueAmount(for: entry))

                                NavigationLink {
                                    InterestDetailView(entry: entry, viewModel: viewModel)
                                } label: {
                                    OverviewTile(
                                        title: monthStr + " • " + (entry.name.isEmpty ? "Unnamed" : entry.name),
                                        value: amountStr,
                                        systemImage: "clock.badge.checkmark",
                                        tint: .indigo
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                    }
                }
            }

            if viewModel.entries.isEmpty {
                VStack(spacing: 8) {
                    Text("No entries yet")
                        .font(.headline)
                    Text("Add one from the Interest List tab.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            }
        }
        .onAppear {
            viewModel.reload()
        }
        .refreshable {
            viewModel.reload()
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct OverviewTile: View {
    let title: String
    let value: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(tint.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Image(systemName: systemImage)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(tint)
                }
                Spacer(minLength: 0)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.title3.weight(.semibold))
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.background)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.05))
                )
        )
    }
}

#Preview("Overview Preview") {
    // Mock data for preview
    let vm = InterestListViewModel()
    vm.entries = [
        InterestEntry(name: "Savings A", amount: 50000, startDate: Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 10))!, roi: 2.0, timePeriod: .monthly),
        InterestEntry(name: "Fixed Deposit", amount: 120000, startDate: Calendar.current.date(from: DateComponents(year: 2025, month: 3, day: 1))!, roi: 1.5, timePeriod: .quarterly),
        InterestEntry(name: "Education Fund", amount: 200000, startDate: Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 10))!, roi: 2.2, timePeriod: .halfYearly),
        InterestEntry(name: "Long Term Bond", amount: 300000, startDate: Calendar.current.date(from: DateComponents(year: 2025, month: 1, day: 1))!, roi: 2.8, timePeriod: .yearly)
    ]

    return NavigationStack {
        InterestOverviewView(viewModel: vm)
            .navigationTitle("Overview")
    }
}
