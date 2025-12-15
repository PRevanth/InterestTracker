//
//  AddInterestView.swift
//  InterestTracker
//
//  Created by Admin on 12/6/25.
//


import SwiftUI

struct AddInterestView: View {
    @Environment(\.dismiss) private var dismiss
    
    @ObservedObject var viewModel: InterestListViewModel
    
    @State private var name: String = ""
    @State private var amountString: String = ""
    @State private var startDate: Date = Date()
    @State private var roiString: String = "2.0"
    @State private var timePeriod: TimePeriod = .monthly
    @State private var paid: Bool = false
    @State private var paidDate: Date? = nil
    @State private var notes: String = ""
    
    private var amount: Double { Double(amountString) ?? 0 }
    private var roi: Double { Double(roiString) ?? 0 }
    private var previewInterest: Double {
        amount * roi * 0.01 * Double(timePeriod.months)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Name", text: $name)
                    TextField("Amount", text: $amountString)
                        .keyboardType(.decimalPad)
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                    DatePicker("Last Paid", selection: Binding(get: { paidDate ?? Date() }, set: { paidDate = $0 }), displayedComponents: .date)
                        .opacity(paidDate == nil ? 0.6 : 1)
                        .onTapGesture { if paidDate == nil { paidDate = Date() } }
                }
                
                Section("ROI") {
                    TextField("ROI (e.g. 1.5, 2.0)", text: $roiString)
                        .keyboardType(.decimalPad)
                    Picker("Time Period", selection: $timePeriod) {
                        ForEach(TimePeriod.allCases) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                }
                
                Section("Preview") {
                    Text("Interest: ₹\(previewInterest, specifier: "%.0f")")
                        .font(.headline)
                }
                
                Section("Payment") {
                    Toggle("Marked Paid", isOn: $paid)
                    if paid {
                        DatePicker("Paid Date", selection: Binding(
                            get: { paidDate ?? Date() },
                            set: { paidDate = $0 }
                        ), displayedComponents: .date)
                    }
                }
                
                Section("Notes") {
                    TextEditor(text: $notes)
                }
            }
            .navigationTitle(viewModel.editingEntry == nil ? "Add Entry" : "Edit Entry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let newEntry = InterestEntry(
                            id: viewModel.editingEntry?.id ?? UUID(),
                            name: name,
                            amount: amount,
                            startDate: startDate,
                            roi: roi,
                            timePeriod: timePeriod,
                            paid: paid,
                            paidDate: paidDate,
                            notes: notes,
                            lastPaid: paidDate
                        )
                        viewModel.saveOrUpdate(newEntry)
                        dismiss()
                    }
                    .disabled(amount <= 0 || roi <= 0)
                }
            }
            .onAppear {
                if let p = viewModel.editingEntry {
                    name = p.name
                    amountString = String(format: "%.0f", p.amount)
                    startDate = p.startDate
                    roiString = String(p.roi)
                    timePeriod = p.timePeriod
                    paid = p.paid
                    paidDate = p.lastPaid ?? p.paidDate
                    notes = p.notes ?? ""
                }
            }
        }
    }
}

