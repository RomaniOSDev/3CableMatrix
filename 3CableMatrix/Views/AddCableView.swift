//
//  AddCableView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

struct AddCableView: View {
    @ObservedObject var viewModel: AddCableViewModel
    @Binding var isPresented: Bool

    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [.matrixOk.opacity(0.4), .clear],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 36
                                    )
                                )
                                .frame(width: 64, height: 64)
                            Image(systemName: "cable.connector")
                                .font(.system(size: 32))
                                .foregroundColor(.matrixOk)
                                .shadow(color: .matrixOk.opacity(0.8), radius: 10)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(viewModel.isEditing ? "Edit cable" : "New cable")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.white)
                            Text(viewModel.isEditing ? "Update existing cable entry" : "Create a new cable entry")
                                .font(.caption)
                                .foregroundColor(.matrixOk.opacity(0.8))
                        }
                    }
                    .padding(.top, 8)

                    // Basic info
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Basic info")
                            .font(.caption)
                            .foregroundColor(.matrixOk)

                        VStack(spacing: 10) {
                            TextField("Name", text: $viewModel.name)
                                .foregroundColor(.black)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.16))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                                )

                            TextField("Location", text: $viewModel.location)
                                .foregroundColor(.black)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.16))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                                )
                                .placeholder(when: viewModel.location.isEmpty) {
                                    Text("Where is it?").foregroundColor(.gray)
                                }

                            Toggle(isOn: $viewModel.isFavorite) {
                                HStack(spacing: 6) {
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.matrixOk)
                                    Text("Favorite")
                                        .foregroundColor(.white)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .matrixSectionGradient()

                    // Type & length
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Type & length")
                            .font(.caption)
                            .foregroundColor(.matrixOk)

                        Picker("Type", selection: $viewModel.type) {
                            ForEach(CableType.allCases, id: \.self) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }

                        Picker("Length", selection: $viewModel.length) {
                            ForEach(CableLength.allCases, id: \.self) { length in
                                Text(length.rawValue).tag(length)
                            }
                        }
                    }
                    .padding(16)
                    .matrixSectionGradient()

                    // Status
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Status")
                            .font(.caption)
                            .foregroundColor(.matrixOk)

                        Picker("Status", selection: $viewModel.status) {
                            ForEach(CableStatus.allCases, id: \.self) { status in
                                Text(status.rawValue).tag(status)
                            }
                        }
                        .pickerStyle(.segmented)
                        .tint(viewModel.status.isProblem ? .matrixProblem : .matrixOk)

                        if viewModel.status == .borrowed {
                            TextField("Borrowed to", text: $viewModel.borrowedTo)
                                .foregroundColor(.black)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.16))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                                )

                            DatePicker("Borrowed date", selection: $viewModel.borrowedDate, displayedComponents: .date)
                                .accentColor(.matrixOk)
                        }
                    }
                    .padding(16)
                    .matrixSectionGradient()

                    // Priority
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Priority")
                            .font(.caption)
                            .foregroundColor(.matrixOk)

                        Picker("Priority", selection: $viewModel.priority) {
                            ForEach(CablePriority.allCases, id: \.self) { p in
                                Text(p.rawValue).tag(p)
                            }
                        }
                    }
                    .padding(16)
                    .matrixSectionGradient()

                    // Purchase & link
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Purchase & link")
                            .font(.caption)
                            .foregroundColor(.matrixOk)

                        Toggle("Track purchase date", isOn: Binding(
                            get: { viewModel.purchaseDate != nil },
                            set: { viewModel.purchaseDate = $0 ? Date() : nil }
                        ))
                        .foregroundColor(.white)

                        if viewModel.purchaseDate != nil {
                            DatePicker("Purchase date", selection: Binding(
                                get: { viewModel.purchaseDate ?? Date() },
                                set: { viewModel.purchaseDate = $0 }
                            ), displayedComponents: .date)
                            .accentColor(.matrixOk)
                        }

                        TextField("Product URL", text: $viewModel.productURL)
                            .foregroundColor(.black)
                            .keyboardType(.URL)
                            .autocapitalization(.none)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.16))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
                            )
                            .placeholder(when: viewModel.productURL.isEmpty) {
                                Text("Store link").foregroundColor(.gray)
                            }
                    }
                    .padding(16)
                    .matrixSectionGradient()

                    // Tags
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tags")
                            .font(.caption)
                            .foregroundColor(.matrixOk)

                        TextField("Tags (comma separated)", text: $viewModel.tagInput)
                            .foregroundColor(.black)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.16))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
                            )
                            .placeholder(when: viewModel.tagInput.isEmpty) {
                                Text("e.g. office, travel").foregroundColor(.gray)
                            }
                    }
                    .padding(16)
                    .matrixSectionGradient()

                    // Notes
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Notes")
                            .font(.caption)
                            .foregroundColor(.matrixOk)

                        TextEditor(text: $viewModel.notes)
                            .frame(minHeight: 120)
                            .foregroundColor(.black)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .scrollContentBackground(.hidden)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.16))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
                            )
                    }
                    .padding(16)
                    .matrixSectionGradient()
                }
                .padding(.horizontal)
                .padding(.top, 16)
                .padding(.bottom, 140)
            }

            VStack {
                Spacer()
                HStack {
                    Button(action: {
                        isPresented = false
                    }) {
                        Text("Cancel")
                            .foregroundColor(.matrixProblem)
                            .fontWeight(.semibold)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.08), Color.white.opacity(0.04)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.matrixProblem.opacity(0.5), lineWidth: 1.5)
                            )
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                    }

                    Button(action: {
                        viewModel.save()
                        if viewModel.isValid {
                            isPresented = false
                        }
                    }) {
                        Text("Save")
                            .fontWeight(.bold)
                            .foregroundColor(Color.matrixBackground)
                            .padding()
                            .frame(maxWidth: .infinity)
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
                    .disabled(!viewModel.isValid)
                    .opacity(viewModel.isValid ? 1.0 : 0.5)
                }
                .padding()
                .background(
                    LinearGradient(
                        colors: [Color.matrixBackground, Color.matrixBackground.opacity(0.98)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea(edges: .bottom)
                )
            }
        }
        .navigationBarHidden(true)
    }
}
