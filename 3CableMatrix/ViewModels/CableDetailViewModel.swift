//
//  CableDetailViewModel.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import Foundation
import Combine

final class CableDetailViewModel: ObservableObject {
    @Published private(set) var cable: Cable

    private let store: CableStore

    init(cable: Cable, store: CableStore = .shared) {
        self.cable = cable
        self.store = store
    }

    func refreshFromStore() {
        if let updated = store.cables.first(where: { $0.id == cable.id }) {
            cable = updated
        }
    }

    func markAsReturned() {
        cable.status = .available
        cable.borrowedTo = nil
        cable.borrowedDate = nil
        store.update(cable)
    }

    func delete() {
        store.delete(cable)
    }
}
