//
//  CableCollectionsViewModel.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import Foundation
import Combine

final class CableCollectionsViewModel: ObservableObject {
    @Published private(set) var collections: [CableCollection] = []
    @Published private(set) var cables: [Cable] = []

    private var cancellables = Set<AnyCancellable>()
    private let collectionStore: CollectionStore
    private let cableStore: CableStore

    init(collectionStore: CollectionStore = .shared, cableStore: CableStore = .shared) {
        self.collectionStore = collectionStore
        self.cableStore = cableStore
        bind()
    }

    private func bind() {
        collectionStore.$collections
            .receive(on: DispatchQueue.main)
            .assign(to: \.collections, on: self)
            .store(in: &cancellables)
        cableStore.$cables
            .receive(on: DispatchQueue.main)
            .assign(to: \.cables, on: self)
            .store(in: &cancellables)
    }

    func cables(for collection: CableCollection) -> [Cable] {
        collectionStore.cables(for: collection)
    }

    func addCollection(_ collection: CableCollection) {
        collectionStore.add(collection)
    }

    func updateCollection(_ collection: CableCollection) {
        collectionStore.update(collection)
    }

    func deleteCollection(_ collection: CableCollection) {
        collectionStore.delete(collection)
    }

    func addCable(_ cable: Cable, to collection: CableCollection) {
        var updated = collection
        if !updated.cableIds.contains(cable.id) {
            updated.cableIds.append(cable.id)
            collectionStore.update(updated)
        }
    }

    func removeCable(_ cable: Cable, from collection: CableCollection) {
        var updated = collection
        updated.cableIds.removeAll { $0 == cable.id }
        collectionStore.update(updated)
    }
}
