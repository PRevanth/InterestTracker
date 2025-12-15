//
//  InterestListViewModel.swift
//  InterestTracker
//
//  Created by Admin on 12/6/25.
//


import Foundation
import SwiftUI
import Combine

@MainActor
final class InterestListViewModel: ObservableObject {
    @Published var entries: [InterestEntry] = [] {
        didSet { save() }
    }
    
    @Published var editingEntry: InterestEntry? = nil
    
    private let storageKey = "InterestEntries"
    
    init() {
        load()
    }
    
    // MARK: - Editing State
    func beginAdd() {
        editingEntry = nil
    }

    func beginEdit(_ entry: InterestEntry) {
        editingEntry = entry
    }

    func saveOrUpdate(_ entry: InterestEntry) {
        if let idx = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[idx] = entry
        } else {
            entries.append(entry)
        }
    }
    
    // MARK: - Intent(s)
    
    func add(_ entry: InterestEntry) {
        entries.append(entry)
    }
    
    func delete(at offsets: IndexSet) {
        entries.remove(atOffsets: offsets)
    }
    
    func reload() {
        load()
    }
    
    // MARK: - Persistence (could later move to a Repository)
    
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        do {
            let decoded = try JSONDecoder().decode([InterestEntry].self, from: data)
            entries = decoded
        } catch let error {
            print("Failed to decode entries: \(error)")
        }
    }
    
    private func save() {
        do {
            let data = try JSONEncoder().encode(entries)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch let error {
            print("Failed to encode entries: \(error)")
        }
    }
}
