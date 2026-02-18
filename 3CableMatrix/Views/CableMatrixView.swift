//
//  CableMatrixView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

struct CableMatrixView: View {
    @ObservedObject var viewModel: CableMatrixViewModel
    @State private var showingAdd = false
    @State private var selectedCableForEdit: Cable?

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.matrixBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("CableMatrix")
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

                        Text(viewModel.totalCountText)
                            .font(.subheadline)
                            .foregroundColor(.matrixOk.opacity(0.8))
                    }
                    .padding(.horizontal)
                    .padding(.top, 24)

                    if viewModel.cables.isEmpty {
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [.matrixOk.opacity(0.3), .clear],
                                            center: .center,
                                            startRadius: 0,
                                            endRadius: 50
                                        )
                                    )
                                    .frame(width: 100, height: 100)
                                Image(systemName: "cable.connector")
                                    .font(.system(size: 48))
                                    .foregroundColor(.matrixOk)
                                    .shadow(color: .matrixOk.opacity(0.6), radius: 12)
                            }
                            Text("No cables yet")
                                .foregroundColor(.white)
                                .font(.headline)
                            Text("Tap the + button to add your first cable.")
                                .foregroundColor(.gray)
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity, minHeight: 300)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color.white.opacity(0.06), Color.white.opacity(0.02)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.matrixOk.opacity(0.3), lineWidth: 1)
                        )
                    } else {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.cables) { cable in
                                NavigationLink(
                                    destination: CableDetailView(viewModel: CableDetailViewModel(cable: cable))
                                ) {
                                    CableCardView(cable: cable)
                                        .contextMenu {
                                            Button {
                                                viewModel.toggleFavorite(cable)
                                            } label: {
                                                Label(
                                                    cable.isFavorite ? "Remove from favorites" : "Add to favorites",
                                                    systemImage: cable.isFavorite ? "star.slash" : "star"
                                                )
                                            }
                                        }
                                        .onLongPressGesture {
                                            viewModel.toggleFavorite(cable)
                                        }
                                }
                            }
                            .onDelete { indexSet in
                                viewModel.delete(at: indexSet)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 80)
                    }
                }
            }

            Button(action: {
                selectedCableForEdit = nil
                showingAdd = true
            }) {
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
            .sheet(isPresented: $showingAdd) {
                NavigationView {
                    AddCableView(
                        viewModel: AddCableViewModel(cable: selectedCableForEdit),
                        isPresented: $showingAdd
                    )
                }
            }
        }
        .navigationBarHidden(true)
    }
}
