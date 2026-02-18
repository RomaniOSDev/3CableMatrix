//
//  ContentView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

enum TabTag: Int {
    case home = 0
    case matrix = 1
    case analytics = 2
    case search = 3
    case collections = 4
    case settings = 5
}

struct ContentView: View {
    @StateObject private var matrixViewModel = CableMatrixViewModel()
    @StateObject private var analyticsViewModel = CableAnalyticsViewModel()
    @State private var selectedTab: TabTag = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationView {
                HomeView(viewModel: matrixViewModel, analyticsViewModel: analyticsViewModel, selectedTab: $selectedTab)
            }
            .tabItem {
                Image(systemName: "house.fill")
                Text("Home")
            }
            .tag(TabTag.home)

            NavigationView {
                CableMatrixView(viewModel: matrixViewModel)
            }
            .tabItem {
                Image(systemName: "square.grid.2x2")
                Text("Matrix")
            }
            .tag(TabTag.matrix)

            NavigationView {
                CableAnalyticsView(viewModel: analyticsViewModel)
            }
            .tabItem {
                Image(systemName: "chart.bar.xaxis")
                Text("Analytics")
            }
            .tag(TabTag.analytics)

            NavigationView {
                CableSearchView(viewModel: CableSearchViewModel())
            }
            .tabItem {
                Image(systemName: "magnifyingglass")
                Text("Search")
            }
            .tag(TabTag.search)

            NavigationView {
                CableCollectionsView(viewModel: CableCollectionsViewModel())
            }
            .tabItem {
                Image(systemName: "folder.fill")
                Text("Collections")
            }
            .tag(TabTag.collections)

            NavigationView {
                SettingsView()
            }
            .tabItem {
                Image(systemName: "gearshape.fill")
                Text("Settings")
            }
            .tag(TabTag.settings)
        }
        .accentColor(.matrixOk)
        .preferredColorScheme(.light)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

