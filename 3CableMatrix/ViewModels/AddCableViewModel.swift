//
//  AddCableViewModel.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import Foundation
import Combine

final class AddCableViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var type: CableType = .usbc
    @Published var length: CableLength = .short
    @Published var status: CableStatus = .available
    @Published var location: String = ""
    @Published var borrowedTo: String = ""
    @Published var borrowedDate: Date = Date()
    @Published var notes: String = ""
    @Published var isFavorite: Bool = false
    @Published var priority: CablePriority = .ordinary
    @Published var purchaseDate: Date?
    @Published var productURL: String = ""
    @Published var tagInput: String = ""

    var tags: [String] {
        tagInput.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    var isEditing: Bool {
        existingCable != nil
    }

    private let store: CableStore
    private let existingCable: Cable?

    init(store: CableStore = .shared, cable: Cable? = nil) {
        self.store = store
        self.existingCable = cable
        if let cable {
            name = cable.name
            type = cable.type
            length = cable.length
            status = cable.status
            location = cable.location
            borrowedTo = cable.borrowedTo ?? ""
            borrowedDate = cable.borrowedDate ?? Date()
            notes = cable.notes
            isFavorite = cable.isFavorite
            priority = cable.priority
            purchaseDate = cable.purchaseDate
            productURL = cable.productURL ?? ""
            tagInput = cable.tags.joined(separator: ", ")
        }
    }

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func save() {
        guard isValid else { return }

        let now = Date()
        let finalBorrowedTo: String? = status == .borrowed ? (borrowedTo.isEmpty ? nil : borrowedTo) : nil
        let finalBorrowedDate: Date? = status == .borrowed ? borrowedDate : nil
        let finalProductURL: String? = productURL.trimmingCharacters(in: .whitespaces).isEmpty ? nil : productURL

        if var cable = existingCable {
            cable.name = name
            cable.type = type
            cable.length = length
            cable.status = status
            cable.location = location
            cable.borrowedTo = finalBorrowedTo
            cable.borrowedDate = finalBorrowedDate
            cable.notes = notes
            cable.isFavorite = isFavorite
            cable.priority = priority
            cable.purchaseDate = purchaseDate
            cable.productURL = finalProductURL
            cable.tags = tags
            store.update(cable)
        } else {
            let cable = Cable(
                id: UUID(),
                name: name,
                type: type,
                length: length,
                status: status,
                location: location,
                borrowedTo: finalBorrowedTo,
                borrowedDate: finalBorrowedDate,
                notes: notes,
                isFavorite: isFavorite,
                creationDate: now,
                priority: priority,
                purchaseDate: purchaseDate,
                productURL: finalProductURL,
                tags: tags
            )
            store.add(cable)
        }
    }
}
