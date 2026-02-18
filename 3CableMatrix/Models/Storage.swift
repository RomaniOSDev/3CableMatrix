//
//  Storage.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import Foundation
import Combine
import SwiftUI

// MARK: - CableStore

final class CableStore: ObservableObject {
    static let shared = CableStore()

    @Published var cables: [Cable] = [] {
        didSet { save() }
    }

    private let storageKey = "cable_matrix_storage_key"

    private init() {
        load()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            cables = []
            return
        }
        do {
            cables = try JSONDecoder().decode([Cable].self, from: data)
        } catch {
            cables = []
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(cables)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {}
    }

    func add(_ cable: Cable) {
        cables.append(cable)
    }

    func update(_ cable: Cable) {
        if let index = cables.firstIndex(where: { $0.id == cable.id }) {
            cables[index] = cable
        }
    }

    func delete(at offsets: IndexSet) {
        cables.remove(atOffsets: offsets)
    }

    func delete(_ cable: Cable) {
        cables.removeAll { $0.id == cable.id }
    }
}

// MARK: - CollectionStore

final class CollectionStore: ObservableObject {
    static let shared = CollectionStore()

    @Published var collections: [CableCollection] = [] {
        didSet { save() }
    }

    private let storageKey = "cable_collections_storage_key"
    private let cableStore: CableStore

    init(cableStore: CableStore = .shared) {
        self.cableStore = cableStore
        load()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            collections = []
            return
        }
        do {
            collections = try JSONDecoder().decode([CableCollection].self, from: data)
        } catch {
            collections = []
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(collections)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {}
    }

    func add(_ collection: CableCollection) {
        collections.append(collection)
    }

    func update(_ collection: CableCollection) {
        if let index = collections.firstIndex(where: { $0.id == collection.id }) {
            collections[index] = collection
        }
    }

    func delete(_ collection: CableCollection) {
        collections.removeAll { $0.id == collection.id }
    }

    func cables(for collection: CableCollection) -> [Cable] {
        collection.cableIds.compactMap { id in
            cableStore.cables.first { $0.id == id }
        }
    }
}
