//
//  Color+Extensions.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

// MARK: - Color Palette

extension Color {
    static let matrixBackground = Color(red: 0.19, green: 0.01, blue: 0.29)
    static let matrixOk = Color(red: 0.98, green: 0.82, blue: 0.01)
    static let matrixProblem = Color(red: 0.85, green: 0.03, blue: 0.04)
}

// MARK: - Design Helpers

struct MatrixCardStyle: ViewModifier {
    var accentColor: Color = .matrixOk
    var useGradient: Bool = true

    func body(content: Content) -> some View {
        content
            .background(
                Group {
                    if useGradient {
                        LinearGradient(
                            colors: [Color.white.opacity(0.12), Color.white.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        Color.white.opacity(0.08)
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [accentColor.opacity(0.6), accentColor.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
            .shadow(color: accentColor.opacity(0.15), radius: 12, x: 0, y: 0)
    }
}

struct MatrixButtonGlow: ViewModifier {
    var color: Color = .matrixOk

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.5), radius: 8, x: 0, y: 0)
            .shadow(color: color.opacity(0.3), radius: 16, x: 0, y: 4)
    }
}

struct MatrixSectionGradient: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                LinearGradient(
                    colors: [Color.white.opacity(0.08), Color.white.opacity(0.02)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 2)
    }
}

extension View {
    func matrixCardStyle(accent: Color = .matrixOk, gradient: Bool = true) -> some View {
        modifier(MatrixCardStyle(accentColor: accent, useGradient: gradient))
    }

    func matrixButtonGlow(color: Color = .matrixOk) -> some View {
        modifier(MatrixButtonGlow(color: color))
    }

    func matrixSectionGradient() -> some View {
        modifier(MatrixSectionGradient())
    }
}
