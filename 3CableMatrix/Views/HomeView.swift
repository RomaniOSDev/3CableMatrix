//
//  HomeView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: CableMatrixViewModel
    @ObservedObject var analyticsViewModel: CableAnalyticsViewModel
    @Binding var selectedTab: TabTag
    @State private var showingAdd = false

    var body: some View {
        ZStack {
            backgroundGradient
                .ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    heroSection
                    statsSection
                    primaryActionSection
                    quickActionsSection
                    favoritesSection
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingAdd) {
            NavigationView {
                AddCableView(
                    viewModel: AddCableViewModel(),
                    isPresented: $showingAdd
                )
            }
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        ZStack {
            Color.matrixBackground
            LinearGradient(
                colors: [
                    Color.matrixOk.opacity(0.06),
                    Color.clear,
                    Color.matrixProblem.opacity(0.03)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    // MARK: - Hero Section

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(greeting)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.matrixOk.opacity(0.9))

            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text("CableMatrix")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .tracking(-0.5)

                Image(systemName: "cable.connector")
                    .font(.system(size: 28))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.matrixOk, .matrixOk.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 28)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    // MARK: - Stats Section

    private var statsSection: some View {
        HStack(spacing: 12) {
            StatTile(
                value: analyticsViewModel.total,
                label: "Total",
                icon: "square.stack.3d.up.fill",
                style: .primary
            )
            StatTile(
                value: analyticsViewModel.availableCount,
                label: "Available",
                icon: "checkmark.circle.fill",
                style: .success
            )
            StatTile(
                value: analyticsViewModel.borrowedCount,
                label: "Borrowed",
                icon: "person.fill",
                style: .warning
            )
            StatTile(
                value: analyticsViewModel.problemCount,
                label: "Issues",
                icon: "exclamationmark.triangle.fill",
                style: .danger
            )
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
    }

    // MARK: - Primary Action

    private var primaryActionSection: some View {
        Button {
            showingAdd = true
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.matrixOk.opacity(0.2))
                        .frame(width: 48, height: 48)
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.matrixOk)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Add new cable")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("Track USB-C, HDMI, adapters and more")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.matrixOk.opacity(0.8))
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [.matrixOk.opacity(0.4), .matrixOk.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
    }

    // MARK: - Quick Actions

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick access")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white.opacity(0.9))

            HStack(spacing: 12) {
                QuickActionPill(icon: "square.grid.2x2", label: "All cables") { selectedTab = .matrix }
                QuickActionPill(icon: "magnifyingglass", label: "Search") { selectedTab = .search }
                QuickActionPill(icon: "chart.bar.xaxis", label: "Analytics") { selectedTab = .analytics }
                QuickActionPill(icon: "folder.fill", label: "Collections") { selectedTab = .collections }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
    }

    // MARK: - Favorites

    private var favoritesSection: some View {
        let favorites = viewModel.cables.filter { $0.isFavorite }
        return Group {
            if !favorites.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Favorites")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white.opacity(0.9))
                        Spacer()
                        Button {
                            selectedTab = .search
                        } label: {
                            Text("See all")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.matrixOk)
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Array(favorites.prefix(5))) { cable in
                                NavigationLink(destination: CableDetailView(viewModel: CableDetailViewModel(cable: cable))) {
                                    FavoriteCableChip(cable: cable)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                        .padding(.horizontal, 2)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - Stat Tile

private struct StatTile: View {
    let value: Int
    let label: String
    let icon: String
    let style: StatStyle

    enum StatStyle {
        case primary, success, warning, danger
        var color: Color {
            switch self {
            case .primary: return .white
            case .success: return .matrixOk
            case .warning: return .matrixOk
            case .danger: return .matrixProblem
            }
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(style.color.opacity(0.9))
                Spacer()
            }
            Text("\(value)")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
}

// MARK: - Quick Action Pill

private struct QuickActionPill: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.matrixOk)
                    .frame(height: 24)
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Favorite Cable Chip

private struct FavoriteCableChip: View {
    let cable: Cable

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: cable.type.sfSymbolName)
                .font(.system(size: 16))
                .foregroundColor(cable.status.displayColor)
                .frame(width: 24, alignment: .center)
            Text(cable.name)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .lineLimit(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(cable.status.displayColor.opacity(0.35), lineWidth: 1)
                )
        )
    }
}

