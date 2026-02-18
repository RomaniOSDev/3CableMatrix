//
//  CableSearchViewModel.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import Foundation
import Combine

enum CableSortOption: String, CaseIterable {
    case name = "Name"
    case date = "Date"
    case type = "Type"
    case status = "Status"
    case priority = "Priority"
}

final class CableSearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var selectedTypes: Set<CableType> = []
    @Published var selectedStatuses: Set<CableStatus> = []
    @Published var selectedLocations: Set<String> = []
    @Published var selectedPriorities: Set<CablePriority> = []
    @Published var selectedTags: Set<String> = []
    @Published var sortOption: CableSortOption = .name
    @Published var quickFilter: QuickFilter? = nil

    @Published private(set) var cables: [Cable] = []

    enum QuickFilter {
        case favorites
        case borrowed
        case problems
        case needsReplacement
    }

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

    var allLocations: [String] {
        Array(Set(cables.map { $0.location }.filter { !$0.isEmpty })).sorted()
    }

    var allTags: [String] {
        Array(Set(cables.flatMap { $0.tags })).sorted()
    }

    var filteredCables: [Cable] {
        var result = cables

        if let qf = quickFilter {
            switch qf {
            case .favorites: result = result.filter { $0.isFavorite }
            case .borrowed: result = result.filter { $0.status == .borrowed }
            case .problems: result = result.filter { $0.status.isProblem }
            case .needsReplacement: result = result.filter { $0.needsReplacementReminder }
            }
        }

        result = result.filter { cable in
            if !query.isEmpty {
                let lower = query.lowercased()
                let matchesQuery =
                    cable.name.lowercased().contains(lower) ||
                    cable.location.lowercased().contains(lower) ||
                    (cable.borrowedTo?.lowercased().contains(lower) ?? false) ||
                    cable.tags.contains { $0.lowercased().contains(lower) }
                if !matchesQuery { return false }
            }
            if !selectedTypes.isEmpty && !selectedTypes.contains(cable.type) { return false }
            if !selectedStatuses.isEmpty && !selectedStatuses.contains(cable.status) { return false }
            if !selectedLocations.isEmpty && !selectedLocations.contains(cable.location) { return false }
            if !selectedPriorities.isEmpty && !selectedPriorities.contains(cable.priority) { return false }
            if !selectedTags.isEmpty && Set(cable.tags).isDisjoint(with: selectedTags) { return false }
            return true
        }

        switch sortOption {
        case .name: result.sort { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .date: result.sort { $0.creationDate > $1.creationDate }
        case .type: result.sort { $0.type.rawValue < $1.type.rawValue }
        case .status: result.sort { $0.status.rawValue < $1.status.rawValue }
        case .priority:
            let order: [CablePriority] = [.important, .ordinary, .spare]
            result.sort { c1, c2 in
                let i1 = order.firstIndex(of: c1.priority) ?? 1
                let i2 = order.firstIndex(of: c2.priority) ?? 1
                return i1 < i2
            }
        }

        return result
    }
}
