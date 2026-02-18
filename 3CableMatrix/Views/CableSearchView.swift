//
//  CableSearchView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

struct CableSearchView: View {
    @ObservedObject var viewModel: CableSearchViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                Text("Search")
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

                searchField
                quickFiltersSection
                sortSection
                filtersSection

                if viewModel.filteredCables.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [.matrixOk.opacity(0.3), .clear],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 40
                                    )
                                )
                                .frame(width: 80, height: 80)
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 40))
                                .foregroundColor(.matrixOk)
                                .shadow(color: .matrixOk.opacity(0.6), radius: 8)
                        }
                        Text("No results")
                            .foregroundColor(.white)
                            .font(.headline)
                        Text("Try changing filters or search query.")
                            .foregroundColor(.gray)
                            .font(.caption)
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity)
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
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.filteredCables) { cable in
                                NavigationLink(
                                    destination: CableDetailView(viewModel: CableDetailViewModel(cable: cable))
                                ) {
                                    CableCardView(cable: cable)
                                }
                            }
                        }
                        .padding(.bottom)
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.matrixOk)
                .shadow(color: .matrixOk.opacity(0.4), radius: 4)
            TextField("Search cables", text: $viewModel.query)
                .foregroundColor(.black)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
        }
        .padding(12)
        .background(
            LinearGradient(
                colors: [Color.white.opacity(0.15), Color.white.opacity(0.06)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.matrixOk.opacity(0.4), lineWidth: 1)
        )
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
        .shadow(color: .matrixOk.opacity(0.1), radius: 8)
    }

    private var quickFiltersSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                quickFilterButton(nil, label: "All", icon: "square.grid.2x2")
                quickFilterButton(.favorites, label: "Favorites", icon: "star.fill")
                quickFilterButton(.borrowed, label: "Borrowed", icon: "person.fill")
                quickFilterButton(.problems, label: "Problems", icon: "exclamationmark.triangle")
                quickFilterButton(.needsReplacement, label: "Needs replacement", icon: "clock.badge")
            }
        }
        .padding(.vertical, 4)
    }

    private func quickFilterButton(_ filter: CableSearchViewModel.QuickFilter?, label: String, icon: String) -> some View {
        let selected = viewModel.quickFilter == filter
        return Button {
            viewModel.quickFilter = viewModel.quickFilter == filter ? nil : filter
        } label: {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .shadow(color: selected ? .matrixOk.opacity(0.5) : .clear, radius: 4)
                Text(label)
                    .font(.caption)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                LinearGradient(
                    colors: selected
                        ? [Color.matrixOk.opacity(0.2), Color.matrixOk.opacity(0.08)]
                        : [Color.white.opacity(0.08), Color.white.opacity(0.03)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        selected ? Color.matrixOk.opacity(0.8) : Color.white.opacity(0.3),
                        lineWidth: selected ? 2 : 1
                    )
            )
            .cornerRadius(12)
            .foregroundColor(selected ? .matrixOk : .white)
            .shadow(color: selected ? .matrixOk.opacity(0.3) : .black.opacity(0.2), radius: selected ? 6 : 4, x: 0, y: 2)
        }
    }

    private var sortSection: some View {
        HStack {
            Text("Sort by")
                .font(.caption)
                .foregroundColor(.matrixOk)
            Picker("Sort", selection: $viewModel.sortOption) {
                ForEach(CableSortOption.allCases, id: \.self) { opt in
                    Text(opt.rawValue).tag(opt)
                }
            }
            .pickerStyle(.menu)
            .accentColor(.matrixOk)
            Spacer()
        }
    }

    private var filtersSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            filterChips(
                title: "Type",
                items: CableType.allCases,
                isSelected: { viewModel.selectedTypes.contains($0) },
                toggle: { type in
                    if viewModel.selectedTypes.contains(type) {
                        viewModel.selectedTypes.remove(type)
                    } else {
                        viewModel.selectedTypes.insert(type)
                    }
                },
                label: { $0.rawValue }
            )

            filterChips(
                title: "Status",
                items: CableStatus.allCases,
                isSelected: { viewModel.selectedStatuses.contains($0) },
                toggle: { status in
                    if viewModel.selectedStatuses.contains(status) {
                        viewModel.selectedStatuses.remove(status)
                    } else {
                        viewModel.selectedStatuses.insert(status)
                    }
                },
                label: { $0.rawValue }
            )

            filterChips(
                title: "Location",
                items: viewModel.allLocations,
                isSelected: { viewModel.selectedLocations.contains($0) },
                toggle: { location in
                    if viewModel.selectedLocations.contains(location) {
                        viewModel.selectedLocations.remove(location)
                    } else {
                        viewModel.selectedLocations.insert(location)
                    }
                },
                label: { $0 }
            )

            filterChips(
                title: "Priority",
                items: CablePriority.allCases,
                isSelected: { viewModel.selectedPriorities.contains($0) },
                toggle: { priority in
                    if viewModel.selectedPriorities.contains(priority) {
                        viewModel.selectedPriorities.remove(priority)
                    } else {
                        viewModel.selectedPriorities.insert(priority)
                    }
                },
                label: { $0.rawValue }
            )

            filterChips(
                title: "Tags",
                items: viewModel.allTags,
                isSelected: { viewModel.selectedTags.contains($0) },
                toggle: { tag in
                    if viewModel.selectedTags.contains(tag) {
                        viewModel.selectedTags.remove(tag)
                    } else {
                        viewModel.selectedTags.insert(tag)
                    }
                },
                label: { $0 }
            )
        }
    }

    private func filterChips<Item: Hashable>(
        title: String,
        items: [Item],
        isSelected: @escaping (Item) -> Bool,
        toggle: @escaping (Item) -> Void,
        label: @escaping (Item) -> String
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.matrixOk)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items, id: \.self) { item in
                        let selected = isSelected(item)
                        Button(action: { toggle(item) }) {
                            Text(label(item))
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    LinearGradient(
                                        colors: selected
                                            ? [Color.matrixOk.opacity(0.2), Color.matrixOk.opacity(0.06)]
                                            : [Color.white.opacity(0.06), Color.white.opacity(0.02)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(selected ? Color.matrixOk.opacity(0.7) : Color.white.opacity(0.25), lineWidth: selected ? 1.5 : 1)
                                )
                                .cornerRadius(12)
                                .foregroundColor(selected ? .matrixOk : .white)
                                .shadow(color: selected ? .matrixOk.opacity(0.2) : .black.opacity(0.15), radius: selected ? 4 : 2, x: 0, y: 1)
                        }
                    }
                }
            }
        }
    }
}
