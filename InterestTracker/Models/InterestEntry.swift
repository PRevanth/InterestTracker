//
//  InterestEntry.swift
//  InterestTracker
//
//  Created by Admin on 12/6/25.
//

import Foundation

struct InterestEntry: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var amount: Double
    var startDate: Date
    var roi: Double
    var timePeriod: TimePeriod
    var paid: Bool = false
    var paidDate: Date? = nil
    var lastPaid: Date? = nil
    var notes: String?
    
    var interest: Double {
        amount * roi * 0.01 * Double(timePeriod.months)
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, name, amount, startDate, roi, timePeriod, paid, paidDate, notes, lastPaid
    }

    init(id: UUID = UUID(),
         name: String,
         amount: Double,
         startDate: Date,
         roi: Double,
         timePeriod: TimePeriod,
         paid: Bool = false,
         paidDate: Date? = nil,
         notes: String? = nil,
         lastPaid: Date? = nil) {
        self.id = id
        self.name = name
        self.amount = amount
        self.startDate = startDate
        self.roi = roi
        self.timePeriod = timePeriod
        self.paid = paid
        self.paidDate = paidDate
        self.notes = notes
        self.lastPaid = lastPaid
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.name = try container.decode(String.self, forKey: .name)
        self.amount = try container.decode(Double.self, forKey: .amount)
        self.startDate = try container.decode(Date.self, forKey: .startDate)
        self.roi = try container.decode(Double.self, forKey: .roi)
        self.timePeriod = try container.decode(TimePeriod.self, forKey: .timePeriod)

        // Backward-compatible defaults
        self.paid = try container.decodeIfPresent(Bool.self, forKey: .paid) ?? false
        self.paidDate = try container.decodeIfPresent(Date.self, forKey: .paidDate)
        self.notes = try container.decodeIfPresent(String.self, forKey: .notes)
        self.lastPaid = try container.decodeIfPresent(Date.self, forKey: .lastPaid)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(amount, forKey: .amount)
        try container.encode(startDate, forKey: .startDate)
        try container.encode(roi, forKey: .roi)
        try container.encode(timePeriod, forKey: .timePeriod)
        try container.encode(paid, forKey: .paid)
        try container.encodeIfPresent(paidDate, forKey: .paidDate)
        try container.encodeIfPresent(notes, forKey: .notes)
        try container.encodeIfPresent(lastPaid, forKey: .lastPaid)
    }
}

enum TimePeriod: String, CaseIterable, Codable, Identifiable {
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case halfYearly = "Half-Yearly"
    case yearly = "Yearly"
    
    var id: String { rawValue }
    
    var months: Int {
        switch self {
        case .monthly: return 1
        case .quarterly: return 3
        case .halfYearly: return 6
        case .yearly: return 12
        }
    }
}

