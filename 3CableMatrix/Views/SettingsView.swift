//
//  SettingsView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI
import StoreKit

struct SettingsView: View {
    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Settings")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                    VStack(spacing: 0) {
                        SettingsRow(
                            icon: "star.fill",
                            title: "Rate Us",
                            subtitle: "Enjoying CableMatrix? Leave a review"
                        ) {
                            rateApp()
                        }

                        Divider()
                            .background(Color.white.opacity(0.1))
                            .padding(.leading, 56)

                        SettingsRow(
                            icon: "hand.raised.fill",
                            title: "Privacy Policy",
                            subtitle: "How we handle your data"
                        ) {
                            openURL("https://www.termsfeed.com/live/f8790c6a-e1ee-4f00-8ffb-1f05c57b9237")
                        }

                        Divider()
                            .background(Color.white.opacity(0.1))
                            .padding(.leading, 56)

                        SettingsRow(
                            icon: "doc.text.fill",
                            title: "Terms of Use",
                            subtitle: "Terms and conditions"
                        ) {
                            openURL("https://www.termsfeed.com/live/1924ab0c-bf05-4ee4-8178-c2854fbbc9de")
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white.opacity(0.06))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 40)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }

    private func openURL(_ string: String) {
        if let url = URL(string: string) {
            UIApplication.shared.open(url)
        }
    }
}

private struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.matrixOk)
                    .frame(width: 28, alignment: .center)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding(16)
        }
        .buttonStyle(.plain)
    }
}
