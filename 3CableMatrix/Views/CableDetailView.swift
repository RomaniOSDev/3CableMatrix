//
//  CableDetailView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

struct CableDetailView: View {
    @ObservedObject var viewModel: CableDetailViewModel
    @State private var showingEdit = false

    private var statusColor: Color {
        viewModel.cable.status.displayColor
    }

    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HStack {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [statusColor.opacity(0.4), statusColor.opacity(0.1)],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 40
                                    )
                                )
                                .frame(width: 80, height: 80)
                            Image(systemName: viewModel.cable.type.sfSymbolName)
                                .font(.system(size: 48))
                                .foregroundColor(statusColor)
                                .shadow(color: statusColor.opacity(0.6), radius: 12)
                        }

                        Spacer()

                        if viewModel.cable.isFavorite {
                            Image(systemName: "star.fill")
                                .foregroundColor(.matrixOk)
                                .font(.title)
                                .shadow(color: .matrixOk.opacity(0.6), radius: 6)
                        }
                    }

                    Text(viewModel.cable.name)
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 2)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Type:")
                                .foregroundColor(.matrixOk)
                            Spacer()
                            Text(viewModel.cable.type.rawValue)
                                .foregroundColor(.white)
                        }

                        HStack {
                            Text("Length:")
                                .foregroundColor(.matrixOk)
                            Spacer()
                            Text(viewModel.cable.length.rawValue)
                                .foregroundColor(.white)
                        }

                        HStack {
                            Text("Location:")
                                .foregroundColor(.matrixOk)
                            Spacer()
                            Text(viewModel.cable.location.isEmpty ? "Unknown" : viewModel.cable.location)
                                .foregroundColor(statusColor)
                        }
                    }
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color.white.opacity(0.14), Color.white.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(statusColor.opacity(0.4), lineWidth: 1)
                    )
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Status")
                            .font(.headline)
                            .foregroundColor(.matrixOk)

                        Text(viewModel.cable.status.rawValue)
                            .font(.title3)
                            .bold()
                            .foregroundColor(statusColor)

                        if viewModel.cable.status == .borrowed {
                            if let person = viewModel.cable.borrowedTo, !person.isEmpty {
                                Text("Borrowed to: \(person)")
                                    .foregroundColor(.matrixProblem)
                            }
                            if let date = viewModel.cable.borrowedDate {
                                Text("Borrowed on: \(date.formatted(date: .abbreviated, time: .omitted))")
                                    .foregroundColor(.gray)
                            }
                        }
                    }

                    if viewModel.cable.needsReplacementReminder {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.matrixProblem)
                                .shadow(color: .matrixProblem.opacity(0.5), radius: 4)
                            Text("May need replacement (purchased \(Cable.replacementReminderYears)+ years ago)")
                                .font(.caption)
                                .foregroundColor(.matrixProblem)
                        }
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color.matrixProblem.opacity(0.3), Color.matrixProblem.opacity(0.15)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.matrixProblem.opacity(0.5), lineWidth: 1)
                        )
                        .cornerRadius(12)
                        .shadow(color: .matrixProblem.opacity(0.2), radius: 6)
                    }

                    if !viewModel.cable.tags.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tags")
                                .font(.headline)
                                .foregroundColor(.matrixOk)
                            Text(viewModel.cable.tags.joined(separator: ", "))
                                .foregroundColor(.white)
                                .font(.caption)
                        }
                    }

                    if let urlString = viewModel.cable.productURL, !urlString.isEmpty, let url = URL(string: urlString) {
                        Link(destination: url) {
                            HStack {
                                Image(systemName: "link")
                                Text("Open product link")
                            }
                            .foregroundColor(.matrixOk)
                            .font(.subheadline)
                        }
                    }

                    if let purchaseDate = viewModel.cable.purchaseDate {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Purchased")
                                .font(.caption)
                                .foregroundColor(.matrixOk)
                            Text(purchaseDate.formatted(date: .long, time: .omitted))
                                .foregroundColor(.white)
                                .font(.subheadline)
                        }
                    }

                    HStack {
                        Image(systemName: viewModel.cable.priority.sfSymbolName)
                            .foregroundColor(.matrixOk)
                        Text("Priority: \(viewModel.cable.priority.rawValue)")
                            .foregroundColor(.white)
                            .font(.caption)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes")
                            .font(.headline)
                            .foregroundColor(.matrixOk)

                        if viewModel.cable.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Text("No notes yet.")
                                .foregroundColor(.gray)
                        } else {
                            Text(viewModel.cable.notes)
                                .foregroundColor(.white)
                        }
                    }

                    VStack(spacing: 12) {
                        if viewModel.cable.status == .borrowed {
                            Button(action: {
                                viewModel.markAsReturned()
                            }) {
                                Text("Mark as returned")
                                    .fontWeight(.bold)
                                    .foregroundColor(Color.matrixBackground)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        LinearGradient(
                                            colors: [.matrixOk, .matrixOk.opacity(0.85)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .cornerRadius(12)
                                    .shadow(color: .matrixOk.opacity(0.5), radius: 8)
                                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                            }
                        }

                        Button(action: {
                            showingEdit = true
                        }) {
                            Text("Edit")
                                .fontWeight(.bold)
                                .foregroundColor(.matrixOk)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.06))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(
                                                    LinearGradient(
                                                        colors: [.matrixOk.opacity(0.9), .matrixOk.opacity(0.5)],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    ),
                                                    lineWidth: 2
                                                )
                                        )
                                )
                                .shadow(color: .matrixOk.opacity(0.2), radius: 6)
                                .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
                        }

                        Button(role: .destructive, action: {
                            viewModel.delete()
                        }) {
                            Text("Delete")
                                .fontWeight(.bold)
                                .foregroundColor(.matrixProblem)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.refreshFromStore()
        }
        .sheet(isPresented: $showingEdit) {
            NavigationView {
                AddCableView(
                    viewModel: AddCableViewModel(cable: viewModel.cable),
                    isPresented: $showingEdit
                )
            }
        }
    }
}
