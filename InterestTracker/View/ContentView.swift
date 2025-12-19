//
//  ContentView.swift
//  InterestTracker
//
//  Created by Admin on 12/6/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext)
    private var modelContext
    @Query private var items: [Item]
    
    @StateObject private var viewModel = InterestListViewModel()
    @State private var showingAdd = false
    
    var body: some View {
        TabView {
            // Overview Tab
            NavigationStack {
                InterestOverviewView(viewModel: viewModel)
                    .navigationTitle("Overview")
            }
            .tabItem {
                Label("Overview", systemImage: "chart.pie.fill")
            }
            
            // Interest List Tab
            NavigationStack {
                List {
                    ForEach(viewModel.entries) { entry in
                        NavigationLink {
                            InterestDetailView(entry: entry, viewModel: viewModel)
                        } label: {
                            InterestRow(entry: entry)
                        }
                    }
                    .onDelete(perform: viewModel.delete)
                }
                .navigationTitle("Interest Tracker")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showingAdd = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
                .sheet(isPresented: $showingAdd) {
                    AddInterestView(viewModel: viewModel)
                }
            }
            .tabItem {
                Label("Interest List", systemImage: "list.bullet")
            }
        }
    }
}

struct InterestRow: View {
    let entry: InterestEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.name.isEmpty ? "Unnamed" : entry.name)
                .font(.headline)
            Text("Amount: ₹\(entry.amount, specifier: "%.0f")")
            Text("ROI: \(entry.roi, specifier: "%.2f") rupee • \(entry.timePeriod.rawValue)")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("Interest: ₹\(entry.interest, specifier: "%.0f")")
                .font(.caption)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
