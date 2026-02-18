//
//  CableAnalyticsView.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import SwiftUI

struct CableAnalyticsView: View {
    @ObservedObject var viewModel: CableAnalyticsViewModel

    var body: some View {
        ZStack {
            Color.matrixBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Analytics")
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

                    analyticsCards
                    trendsSection
                    mostRelevantSection
                    recommendationsSection
                    typeDistribution
                    locationDistribution
                    recentActivity
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var analyticsCards: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                kpiCard(title: "Total", value: viewModel.total, color: .white, accent: .matrixOk)
                kpiCard(title: "Available", value: viewModel.availableCount, color: .matrixOk, accent: .matrixOk)
            }
            HStack(spacing: 12) {
                kpiCard(title: "Borrowed", value: viewModel.borrowedCount, color: .matrixProblem, accent: .matrixProblem)
                kpiCard(title: "Problem", value: viewModel.problemCount, color: .matrixProblem, accent: .matrixProblem)
            }
        }
    }

    private var trendsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trends (by month)")
                .font(.headline)
                .foregroundColor(.matrixOk)

            if viewModel.cablesByMonth.isEmpty {
                Text("No data yet.")
                    .foregroundColor(.gray)
                    .font(.caption)
            } else {
                ForEach(viewModel.cablesByMonth, id: \.0) { month, count in
                    HStack {
                        Text(month)
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(count)")
                            .foregroundColor(.matrixOk)
                        Rectangle()
                            .fill(
                                LinearGradient(colors: [.matrixOk, .matrixProblem], startPoint: .leading, endPoint: .trailing)
                            )
                            .frame(width: CGFloat(count * 10), height: 6)
                            .cornerRadius(3)
                    }
                    .font(.caption)
                }
            }
        }
    }

    private var mostRelevantSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Most relevant")
                .font(.headline)
                .foregroundColor(.matrixOk)

            if viewModel.mostRelevantCables.isEmpty {
                Text("No borrowed or important cables.")
                    .foregroundColor(.gray)
                    .font(.caption)
            } else {
                ForEach(viewModel.mostRelevantCables) { cable in
                    NavigationLink(destination: CableDetailView(viewModel: CableDetailViewModel(cable: cable))) {
                        HStack {
                            Image(systemName: cable.type.sfSymbolName)
                                .foregroundColor(cable.status.displayColor)
                                .frame(width: 24)
                            VStack(alignment: .leading) {
                                Text(cable.name)
                                    .foregroundColor(.white)
                                    .font(.subheadline)
                                Text("\(cable.type.rawValue) • \(cable.status.rawValue)")
                                    .foregroundColor(.gray)
                                    .font(.caption2)
                            }
                            Spacer()
                            if cable.priority == .important {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.matrixOk)
                                    .font(.caption)
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(
                            LinearGradient(
                                colors: [Color.white.opacity(0.08), Color.white.opacity(0.03)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(cable.status.displayColor.opacity(0.3), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.15), radius: 4)
                    }
                }
            }
        }
    }

    private var recommendationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recommendations")
                .font(.headline)
                .foregroundColor(.matrixOk)

            if viewModel.recommendations.isEmpty {
                Text("All good! No recommendations.")
                    .foregroundColor(.matrixOk)
                    .font(.caption)
            } else {
                ForEach(viewModel.recommendations) { rec in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: rec.icon)
                            .foregroundColor(.matrixOk)
                            .font(.subheadline)
                            .frame(width: 20)
                            .shadow(color: .matrixOk.opacity(0.4), radius: 2)
                        Text(rec.message)
                            .foregroundColor(.white)
                            .font(.caption)
                        Spacer(minLength: 0)
                    }
                    .padding(8)
                    .background(
                        LinearGradient(
                            colors: [Color.white.opacity(0.1), Color.white.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.matrixOk.opacity(0.3), lineWidth: 1)
                    )
                    .cornerRadius(8)
                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                }
            }
        }
    }

    private func kpiCard(title: String, value: Int, color: Color, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(value)")
                .font(.title)
                .bold()
                .foregroundColor(color)
                .shadow(color: color.opacity(0.3), radius: 2)
            Text(title)
                .font(.caption)
                .foregroundColor(accent)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color.white.opacity(0.12), Color.white.opacity(0.04)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(accent.opacity(0.4), lineWidth: 1)
        )
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
        .shadow(color: accent.opacity(0.1), radius: 8)
    }

    private var typeDistribution: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By type")
                .font(.headline)
                .foregroundColor(.matrixOk)

            ForEach(viewModel.countByType, id: \.0) { entry in
                let type = entry.0
                let count = entry.1
                HStack {
                    Text(type.rawValue)
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(count)")
                        .foregroundColor(.matrixOk)
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.matrixOk, .matrixProblem],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: CGFloat(count * 12), height: 8)
                        .cornerRadius(4)
                }
                .font(.caption)
            }
        }
    }

    private var locationDistribution: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By location")
                .font(.headline)
                .foregroundColor(.matrixOk)

            if viewModel.countByLocation.isEmpty {
                Text("No location data yet.")
                    .foregroundColor(.gray)
                    .font(.caption)
            } else {
                Group {
                    GeometryReader { geo in
                        let total = max(1, viewModel.countByLocation.map { $0.1 }.reduce(0, +))
                        let size = min(geo.size.width, 120)
                        ZStack {
                            ForEach(Array(viewModel.countByLocation.enumerated()), id: \.offset) { index, entry in
                                let value = entry.1
                                let angle = Angle(degrees: 360 * Double(value) / Double(total))
                                let startDeg = viewModel.countByLocation.prefix(index).map { $0.1 }.reduce(0, +)
                                let startAngle = Angle(degrees: 360 * Double(startDeg) / Double(total))
                                let endAngle = startAngle + angle
                                let color = index.isMultiple(of: 2) ? Color.matrixOk : Color.matrixProblem

                                PieSlice(startAngle: startAngle, endAngle: endAngle)
                                    .fill(color.opacity(0.9))
                            }
                        }
                        .frame(width: size, height: size)
                    }
                    .frame(height: 130)

                    ForEach(viewModel.countByLocation, id: \.0) { entry in
                        HStack {
                            Circle()
                                .fill(Color.matrixOk)
                                .frame(width: 8, height: 8)
                            Text(entry.0)
                                .foregroundColor(.white)
                            Spacer()
                            Text("\(entry.1)")
                                .foregroundColor(.matrixOk)
                        }
                        .font(.caption)
                    }
                }
            }
        }
    }

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent activity")
                .font(.headline)
                .foregroundColor(.matrixOk)

            if viewModel.recentCables.isEmpty {
                Text("No recent changes.")
                    .foregroundColor(.gray)
                    .font(.caption)
            } else {
                ForEach(viewModel.recentCables) { cable in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(cable.name)
                                .foregroundColor(.white)
                                .font(.subheadline)
                            Text("\(cable.type.rawValue) • \(cable.location)")
                                .foregroundColor(.gray)
                                .font(.caption)
                        }
                        Spacer()
                        Text(cable.creationDate.formatted(date: .abbreviated, time: .omitted))
                            .foregroundColor(.matrixOk)
                            .font(.caption2)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}
