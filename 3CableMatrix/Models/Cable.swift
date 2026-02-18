//
//  Cable.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import Foundation
import SwiftUI

// MARK: - Enums

enum CableType: String, CaseIterable, Codable {
    case usbc = "USB-C"
    case lightning = "Lightning"
    case hdmi = "HDMI"
    case displayport = "DisplayPort"
    case ethernet = "Ethernet"
    case aux = "AUX"
    case rca = "RCA"
    case vga = "VGA"
    case power = "Power adapter"
    case adapter = "Adapter"
    case wireless = "Wireless charger"
    case other = "Other"

    var sfSymbolName: String {
        switch self {
        case .usbc: return "cable.connector"
        case .lightning: return "bolt.horizontal.circle.fill"
        case .hdmi, .displayport: return "display"
        case .ethernet: return "network"
        case .aux: return "headphones"
        case .rca: return "dot.radiowaves.left.and.right"
        case .vga: return "rectangle.connected.to.line.below"
        case .power: return "powerplug.fill"
        case .adapter: return "arrow.left.arrow.right.circle"
        case .wireless: return "wave.3.right"
        case .other: return "questionmark.circle"
        }
    }
}

enum CableLength: String, CaseIterable, Codable {
    case veryShort = "0.3 m"
    case short = "1 m"
    case medium = "2 m"
    case long = "3 m"
    case veryLong = "5+ m"
}

enum CableStatus: String, CaseIterable, Codable {
    case available = "Available"
    case borrowed = "Borrowed"
    case lost = "Lost"
    case broken = "Broken"

    var isProblem: Bool {
        switch self {
        case .available: return false
        case .borrowed, .lost, .broken: return true
        }
    }

    var displayColor: Color {
        isProblem ? .matrixProblem : .matrixOk
    }
}

enum CablePriority: String, CaseIterable, Codable {
    case important = "Important"
    case ordinary = "Ordinary"
    case spare = "Spare"

    var sfSymbolName: String {
        switch self {
        case .important: return "exclamationmark.triangle.fill"
        case .ordinary: return "minus.circle.fill"
        case .spare: return "archivebox.fill"
        }
    }
}

// MARK: - Cable Model

struct Cable: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var type: CableType
    var length: CableLength
    var status: CableStatus
    var location: String
    var borrowedTo: String?
    var borrowedDate: Date?
    var notes: String
    var isFavorite: Bool
    let creationDate: Date
    var priority: CablePriority
    var purchaseDate: Date?
    var productURL: String?
    var tags: [String]

    init(
        id: UUID,
        name: String,
        type: CableType,
        length: CableLength,
        status: CableStatus,
        location: String,
        borrowedTo: String?,
        borrowedDate: Date?,
        notes: String,
        isFavorite: Bool,
        creationDate: Date,
        priority: CablePriority = .ordinary,
        purchaseDate: Date? = nil,
        productURL: String? = nil,
        tags: [String] = []
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.length = length
        self.status = status
        self.location = location
        self.borrowedTo = borrowedTo
        self.borrowedDate = borrowedDate
        self.notes = notes
        self.isFavorite = isFavorite
        self.creationDate = creationDate
        self.priority = priority
        self.purchaseDate = purchaseDate
        self.productURL = productURL
        self.tags = tags
    }

    enum CodingKeys: String, CodingKey {
        case id, name, type, length, status, location, borrowedTo, borrowedDate, notes, isFavorite, creationDate
        case priority, purchaseDate, productURL, tags
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        type = try c.decode(CableType.self, forKey: .type)
        length = try c.decode(CableLength.self, forKey: .length)
        status = try c.decode(CableStatus.self, forKey: .status)
        location = try c.decode(String.self, forKey: .location)
        borrowedTo = try c.decodeIfPresent(String.self, forKey: .borrowedTo)
        borrowedDate = try c.decodeIfPresent(Date.self, forKey: .borrowedDate)
        notes = try c.decode(String.self, forKey: .notes)
        isFavorite = try c.decode(Bool.self, forKey: .isFavorite)
        creationDate = try c.decode(Date.self, forKey: .creationDate)
        priority = try c.decodeIfPresent(CablePriority.self, forKey: .priority) ?? .ordinary
        purchaseDate = try c.decodeIfPresent(Date.self, forKey: .purchaseDate)
        productURL = try c.decodeIfPresent(String.self, forKey: .productURL)
        tags = try c.decodeIfPresent([String].self, forKey: .tags) ?? []
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(type, forKey: .type)
        try c.encode(length, forKey: .length)
        try c.encode(status, forKey: .status)
        try c.encode(location, forKey: .location)
        try c.encodeIfPresent(borrowedTo, forKey: .borrowedTo)
        try c.encodeIfPresent(borrowedDate, forKey: .borrowedDate)
        try c.encode(notes, forKey: .notes)
        try c.encode(isFavorite, forKey: .isFavorite)
        try c.encode(creationDate, forKey: .creationDate)
        try c.encode(priority, forKey: .priority)
        try c.encodeIfPresent(purchaseDate, forKey: .purchaseDate)
        try c.encodeIfPresent(productURL, forKey: .productURL)
        try c.encode(tags, forKey: .tags)
    }

    static let replacementReminderYears = 3

    var needsReplacementReminder: Bool {
        guard let purchase = purchaseDate else { return false }
        let years = Calendar.current.dateComponents([.year], from: purchase, to: Date()).year ?? 0
        return years >= Self.replacementReminderYears
    }
}

// MARK: - CableCollection

struct CableCollection: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var cableIds: [UUID]
    let creationDate: Date

    init(id: UUID = UUID(), name: String, cableIds: [UUID] = [], creationDate: Date = Date()) {
        self.id = id
        self.name = name
        self.cableIds = cableIds
        self.creationDate = creationDate
    }
}
