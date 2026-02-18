//
//  CableCollectionsView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

struct CableCollectionsView: View {
    @ObservedObject var viewModel: CableCollectionsViewModel
    @State private var showingAdd = false

    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                Text("Collections")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.matrixOk, .matrixOk.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: .matrixOk.opacity(0.4), radius: 4)

                if viewModel.collections.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [.matrixOk.opacity(0.35), .clear],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 45
                                    )
                                )
                                .frame(width: 90, height: 90)
                            Image(systemName: "folder.badge.plus")
                                .font(.system(size: 44))
                                .foregroundColor(.matrixOk)
                                .shadow(color: .matrixOk.opacity(0.6), radius: 10)
                        }
                        Text("No collections yet")
                            .foregroundColor(.white)
                            .font(.headline)
                        Text("Create a collection like \"Travel kit\" and add cables to it.")
                            .foregroundColor(.gray)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(
                        LinearGradient(
                            colors: [Color.white.opacity(0.08), Color.white.opacity(0.03)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .cornerRadius(20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.matrixOk.opacity(0.3), lineWidth: 1)
                    )
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.collections) { collection in
                                NavigationLink(destination: CollectionDetailView(collection: collection)) {
                                    HStack {
                                        ZStack {
                                            Circle()
                                                .fill(
                                                    RadialGradient(
                                                        colors: [.matrixOk.opacity(0.3), .clear],
                                                        center: .center,
                                                        startRadius: 0,
                                                        endRadius: 25
                                                    )
                                                )
                                                .frame(width: 48, height: 48)
                                            Image(systemName: "folder.fill")
                                                .foregroundColor(.matrixOk)
                                                .font(.title2)
                                                .shadow(color: .matrixOk.opacity(0.5), radius: 4)
                                        }
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(collection.name)
                                                .font(.headline)
                                                .foregroundColor(.white)
                                            Text("\(collection.cableIds.count) cables")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.matrixOk)
                                            .font(.subheadline)
                                    }
                                    .padding()
                                    .background(
                                        LinearGradient(
                                            colors: [Color.white.opacity(0.12), Color.white.opacity(0.05)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(
                                                LinearGradient(
                                                    colors: [.matrixOk.opacity(0.5), .matrixOk.opacity(0.2)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 1.5
                                            )
                                    )
                                    .cornerRadius(16)
                                    .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)
                                    .shadow(color: .matrixOk.opacity(0.1), radius: 10)
                                }
                            }
                        }
                        .padding(.bottom, 80)
                    }
                }
            }
            .padding()

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: { showingAdd = true }) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [.matrixOk.opacity(0.5), .matrixOk.opacity(0.2)],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 40
                                    )
                                )
                                .frame(width: 64, height: 64)
                                .shadow(color: .matrixOk.opacity(0.6), radius: 16)
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 56))
                                .foregroundColor(.matrixOk)
                                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                                .shadow(color: .matrixOk.opacity(0.5), radius: 12)
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAdd) {
            NavigationView {
                AddCollectionView(isPresented: $showingAdd)
            }
        }
    }
}

struct CollectionDetailView: View {
    let collection: CableCollection
    @StateObject private var viewModel = CableCollectionsViewModel()
    @State private var showingAddCable = false
    @State private var showingEdit = false
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    private var currentCollection: CableCollection {
        viewModel.collections.first { $0.id == collection.id } ?? collection
    }

    private var cables: [Cable] {
        viewModel.cables(for: currentCollection)
    }

    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(collection.name)
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.matrixOk)

                    if cables.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "cable.connector")
                                .font(.system(size: 32))
                                .foregroundColor(.matrixOk)
                            Text("No cables in this collection")
                                .foregroundColor(.gray)
                                .font(.subheadline)
                            Button("Add cables") { showingAddCable = true }
                                .foregroundColor(.matrixOk)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                    } else {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(cables) { cable in
                                VStack(alignment: .leading, spacing: 0) {
                                    NavigationLink(destination: CableDetailView(viewModel: CableDetailViewModel(cable: cable))) {
                                        CableCardView(cable: cable)
                                    }
                                    Button(action: {
                                        viewModel.removeCable(cable, from: currentCollection)
                                    }) {
                                        Text("Remove")
                                            .font(.caption2)
                                            .foregroundColor(.matrixProblem)
                                    }
                                    .padding(.top, 4)
                                }
                            }
                        }
                        .padding(.bottom, 80)
                    }
                }
                .padding()
            }

            VStack {
                Spacer()
                Button(action: { showingAddCable = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add cables")
                    }
                    .font(.headline)
                    .foregroundColor(.matrixOk)
                    .padding()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button("Edit collection") { showingEdit = true }
                    Button(role: .destructive) {
                        viewModel.deleteCollection(currentCollection)
                        dismiss()
                    } label: { Text("Delete collection") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.matrixOk)
                }
            }
        }
        .sheet(isPresented: $showingAddCable) {
            AddCableToCollectionView(collection: currentCollection, isPresented: $showingAddCable)
        }
        .sheet(isPresented: $showingEdit) {
            NavigationView {
                EditCollectionView(collection: currentCollection, isPresented: $showingEdit)
            }
        }
    }
}

struct AddCollectionView: View {
    @Binding var isPresented: Bool
    @State private var name = ""
    @ObservedObject private var viewModel = CableCollectionsViewModel()

    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            Form {
                Section(header: Text("Collection name").foregroundColor(.matrixOk)) {
                    TextField("e.g. Travel kit", text: $name)
                        .foregroundColor(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                }
            }
            .scrollContentBackground(.hidden)

            VStack {
                Spacer()
                HStack {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(.matrixProblem)
                    .padding()

                    Button("Create") {
                        let collection = CableCollection(name: name.isEmpty ? "New collection" : name)
                        viewModel.addCollection(collection)
                        isPresented = false
                    }
                    .fontWeight(.bold)
                    .foregroundColor(Color.matrixBackground)
                    .padding()
                    .background(Color.matrixOk)
                    .cornerRadius(12)
                }
                .padding()
            }
        }
    }
}

struct EditCollectionView: View {
    let collection: CableCollection
    @Binding var isPresented: Bool
    @State private var name: String = ""
    @ObservedObject private var viewModel = CableCollectionsViewModel()

    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            Form {
                Section(header: Text("Collection name").foregroundColor(.matrixOk)) {
                    TextField("Name", text: $name)
                        .foregroundColor(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                }
            }
            .scrollContentBackground(.hidden)
            .onAppear { name = collection.name }

            VStack {
                Spacer()
                HStack {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(.matrixProblem)
                    .padding()

                    Button("Save") {
                        var updated = collection
                        updated.name = name
                        viewModel.updateCollection(updated)
                        isPresented = false
                    }
                    .fontWeight(.bold)
                    .foregroundColor(Color.matrixBackground)
                    .padding()
                    .background(Color.matrixOk)
                    .cornerRadius(12)
                }
                .padding()
            }
        }
    }
}

struct AddCableToCollectionView: View {
    let collection: CableCollection
    @Binding var isPresented: Bool
    @ObservedObject private var viewModel = CableCollectionsViewModel()

    private var currentCollection: CableCollection {
        viewModel.collections.first { $0.id == collection.id } ?? collection
    }

    private var availableCables: [Cable] {
        viewModel.cables.filter { !currentCollection.cableIds.contains($0.id) }
    }

    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                Text("Add cables to collection")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.matrixOk)

                if availableCables.isEmpty {
                    Text("All cables are already in this collection.")
                        .foregroundColor(.gray)
                    Spacer()
                } else {
                    List {
                        ForEach(availableCables) { cable in
                            Button(action: {
                                viewModel.addCable(cable, to: currentCollection)
                            }) {
                                HStack {
                                    Image(systemName: cable.type.sfSymbolName)
                                        .foregroundColor(.matrixOk)
                                    Text(cable.name)
                                        .foregroundColor(.black)
                                    Spacer()
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.matrixOk)
                                }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }

                Button("Done") {
                    isPresented = false
                }
                .fontWeight(.bold)
                .foregroundColor(Color.matrixBackground)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.matrixOk)
                .cornerRadius(12)
            }
            .padding()
        }
    }
}
