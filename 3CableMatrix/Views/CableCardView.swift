//
//  CableCardView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

struct CableCardView: View {
    let cable: Cable

    private var borderColor: Color {
        cable.status.isProblem ? .matrixProblem : .matrixOk
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [borderColor.opacity(0.3), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 20
                            )
                        )
                        .frame(width: 40, height: 40)
                    Image(systemName: cable.type.sfSymbolName)
                        .font(.system(size: 24))
                        .foregroundColor(borderColor)
                        .shadow(color: borderColor.opacity(0.5), radius: 4)
                }
                Spacer()
                if cable.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundColor(.matrixOk)
                        .shadow(color: .matrixOk.opacity(0.6), radius: 4)
                }
            }
            Text(cable.name)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(1)
            Text("\(cable.type.rawValue) • \(cable.length.rawValue)")
                .font(.caption)
                .foregroundColor(.gray)
            HStack {
                Text(cable.location.isEmpty ? "Unknown location" : cable.location)
                    .font(.caption)
                    .bold()
                    .foregroundColor(borderColor)
                Spacer()
                if cable.status == .borrowed, let person = cable.borrowedTo, !person.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "person.fill")
                        Text(person)
                    }
                    .font(.caption)
                    .foregroundColor(.matrixProblem)
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.white.opacity(0.12), Color.white.opacity(0.04)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        colors: [borderColor.opacity(0.8), borderColor.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        .shadow(color: borderColor.opacity(0.15), radius: 12, x: 0, y: 0)
    }
}
