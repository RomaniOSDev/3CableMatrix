//
//  OnboardingView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage = 0

    private let pages: [(icon: String, title: String, subtitle: String)] = [
        ("cable.connector", "Track Your Cables", "Keep all your USB-C, HDMI, adapters and charging cables in one place."),
        ("square.grid.2x2.fill", "Organize & Search", "Find any cable instantly. Add to collections and mark favorites."),
        ("chart.bar.xaxis", "Stay in Control", "See analytics, borrowed items and get replacement reminders.")
    ]

    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPage(
                            icon: pages[index].icon,
                            title: pages[index].title,
                            subtitle: pages[index].subtitle
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                pageIndicator
                    .padding(.top, 24)

                actionButton
                    .padding(.horizontal, 20)
                    .padding(.top, 32)
                    .padding(.bottom, 48)
            }
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<pages.count, id: \.self) { index in
                Circle()
                    .fill(currentPage == index ? Color.matrixOk : Color.white.opacity(0.3))
                    .frame(width: 8, height: 8)
                    .animation(.easeInOut(duration: 0.2), value: currentPage)
            }
        }
    }

    private var actionButton: some View {
        Button {
            if currentPage < pages.count - 1 {
                withAnimation {
                    currentPage += 1
                }
            } else {
                hasCompletedOnboarding = true
            }
        } label: {
            Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                .font(.headline)
                .foregroundColor(Color.matrixBackground)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.matrixOk)
                .cornerRadius(14)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

private struct OnboardingPage: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.matrixOk.opacity(0.15))
                    .frame(width: 140, height: 140)
                Image(systemName: icon)
                    .font(.system(size: 64))
                    .foregroundColor(.matrixOk)
            }

            VStack(spacing: 12) {
                Text(title)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 24)
            }

            Spacer()
            Spacer()
        }
    }
}
