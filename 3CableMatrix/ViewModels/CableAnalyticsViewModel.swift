//
//  CableAnalyticsViewModel.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import Foundation
import Combine

struct AnalyticsRecommendation: Identifiable {
    let id = UUID()
    let message: String
    let icon: String
}

final class CableAnalyticsViewModel: ObservableObject {
    @Published private(set) var cables: [Cable] = []

    private var cancellables = Set<AnyCancellable>()
    private let store: CableStore

    init(store: CableStore = .shared) {
        self.store = store
        bind()
    }

    private func bind() {
        store.$cables
            .receive(on: DispatchQueue.main)
            .assign(to: \.cables, on: self)
            .store(in: &cancellables)
    }

    var total: Int { cables.count }
    var availableCount: Int { cables.filter { $0.status == .available }.count }
    var borrowedCount: Int { cables.filter { $0.status == .borrowed }.count }
    var problemCount: Int { cables.filter { $0.status == .lost || $0.status == .broken }.count }
    var needsReplacementCount: Int { cables.filter { $0.needsReplacementReminder }.count }

    var countByType: [(CableType, Int)] {
        CableType.allCases.map { type in
            (type, cables.filter { $0.type == type }.count)
        }.filter { $0.1 > 0 }
    }

    var countByLocation: [(String, Int)] {
        let grouped = Dictionary(grouping: cables, by: { $0.location.isEmpty ? "Unknown" : $0.location })
        return grouped
            .map { ($0.key, $0.value.count) }
            .sorted { $0.1 > $1.1 }
    }

    var recentCables: [Cable] {
        cables.sorted { $0.creationDate > $1.creationDate }.prefix(10).map { $0 }
    }

    var cablesByMonth: [(String, Int)] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        let grouped = Dictionary(grouping: cables) { formatter.string(from: $0.creationDate) }
        return grouped
            .map { key, items in
                let latest = items.max(by: { $0.creationDate < $1.creationDate })?.creationDate ?? Date.distantPast
                return (key, (items.count, latest))
            }
            .sorted { $0.1.1 > $1.1.1 }
            .map { ($0.0, $0.1.0) }
    }

    var mostRelevantCables: [Cable] {
        cables
            .filter { $0.status == .borrowed || $0.priority == .important }
            .sorted { c1, c2 in
                if c1.status == .borrowed && c2.status != .borrowed { return true }
                if c1.status != .borrowed && c2.status == .borrowed { return false }
                if c1.priority == .important && c2.priority != .important { return true }
                if c1.priority != .important && c2.priority == .important { return false }
                return c1.creationDate > c2.creationDate
            }
            .prefix(5)
            .map { $0 }
    }

    var recommendations: [AnalyticsRecommendation] {
        var list: [AnalyticsRecommendation] = []

        let usbcCount = cables.filter { $0.type == .usbc }.count
        let lightningCount = cables.filter { $0.type == .lightning }.count
        if usbcCount > 0 && lightningCount == 0 {
            list.append(AnalyticsRecommendation(message: "You have \(usbcCount) USB-C cables but no Lightning. Consider adding one for Apple devices.", icon: "bolt.horizontal.circle"))
        }
        if lightningCount > 0 && usbcCount == 0 {
            list.append(AnalyticsRecommendation(message: "You have \(lightningCount) Lightning cables but no USB-C. USB-C is common for modern devices.", icon: "cable.connector"))
        }
        if needsReplacementCount > 0 {
            list.append(AnalyticsRecommendation(message: "\(needsReplacementCount) cable(s) may need replacement (purchased \(Cable.replacementReminderYears)+ years ago).", icon: "exclamationmark.triangle"))
        }
        if problemCount > 0 {
            list.append(AnalyticsRecommendation(message: "\(problemCount) cable(s) are lost or broken. Consider removing or replacing them.", icon: "xmark.circle"))
        }
        if borrowedCount > 0 {
            list.append(AnalyticsRecommendation(message: "\(borrowedCount) cable(s) are currently borrowed. Check if they've been returned.", icon: "person.fill"))
        }

        return list
    }
}
