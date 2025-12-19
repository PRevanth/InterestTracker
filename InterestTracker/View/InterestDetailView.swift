//
//  InterestDetailView.swift
//  InterestTracker
//
//  Created by Admin on 12/6/25.
//

import SwiftUI

struct InterestDetailView: View {
    let entry: InterestEntry
    
    let viewModel: InterestListViewModel
    @State private var showingEdit = false
    
    var body: some View {
        Form {
            Section("Details") {
                Text(entry.name.isEmpty ? "Unnamed" : entry.name)
                Text("Amount: ₹\(entry.amount, specifier: "%.0f")")
                Text("Start Date: \(entry.startDate.formatted(date: .abbreviated, time: .omitted))")
                Text("Last Paid: \(entry.lastPaid?.formatted(date: .abbreviated, time: .omitted) ?? "—")")
            }
            Section("ROI") {
                Text("ROI: \(entry.roi, specifier: "%.2f") rupee")
                Text("Time Period: \(entry.timePeriod.rawValue)")
            }
            Section("Interest") {
                Text("₹\(entry.interest, specifier: "%.0f")")
                    .font(.title3)
            }
            
            Section("Payment") {
                let currentEntry = viewModel.entries.first(where: { $0.id == entry.id })
                Toggle("Marked Paid", isOn: Binding(
                    get: { currentEntry?.paid ?? entry.paid },
                    set: { newValue in
                        var updated = entry
                        updated.paid = newValue
                        if newValue && updated.paidDate == nil { updated.paidDate = Date() }
                        viewModel.saveOrUpdate(updated)
                    }
                ))
                if let paid = currentEntry?.paid,
                    paid == true,
                   let paidDate = (currentEntry?.paidDate ?? entry.paidDate) {
                    DatePicker("Paid Date", selection: Binding(
                        get: { paidDate },
                        set: { newDate in
                            var updated = entry
                            updated.paidDate = newDate
                            updated.paid = true
                            viewModel.saveOrUpdate(updated)
                        }
                    ), displayedComponents: .date)
                }
            }
            
            Section("Notes") {
                Text(entry.notes ?? "")
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") {
                    viewModel.beginEdit(entry)
                    showingEdit = true
                }
            }
        }
        .sheet(isPresented: $showingEdit) {
            AddInterestView(viewModel: viewModel)
        }
        .navigationTitle(entry.name.isEmpty ? "Entry" : entry.name)
    }
}

