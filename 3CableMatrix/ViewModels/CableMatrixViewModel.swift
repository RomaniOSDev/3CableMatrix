//
//  CableMatrixViewModel.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import Foundation
import Combine

final class CableMatrixViewModel: ObservableObject {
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

    var totalCountText: String {
        "\(cables.count) cables in matrix"
    }

    func toggleFavorite(_ cable: Cable) {
        var updated = cable
        updated.isFavorite.toggle()
        store.update(updated)
    }

    func delete(at offsets: IndexSet) {
        store.delete(at: offsets)
    }
}
