//
//  ProgressView.swift
//  Drivah
//

import SwiftUI
import SwiftData
import Charts  // Apple's Swift Charts framework — iOS 16+. Like Recharts but native.

struct ProgressView: View {

    // Two separate @Query declarations — each watches its own table independently.
    // SwiftData re-renders this view if either dataset changes.
    @Query(sort: \QuizResult.date, order: .reverse) private var results: [QuizResult]
    @Query(sort: \Category.order) private var categories: [Category]

    var body: some View {
        NavigationStack {
            Group {
                if results.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            statsRow
                            scoreChart
                            categoryBreakdown
                            recentResults
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Progress")
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 56))
                .foregroundStyle(.tertiary)
            Text("No quiz results yet")
                .font(.headline)
            Text("Complete a quiz to see your progress here")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        // A computed property that returns a view can use `let` bindings before
        // the `return` — you can't do this inside `body` directly because
        // @ViewBuilder interprets every expression as a view.
        let avg = results.isEmpty ? 0 : results.map(\.percentage).reduce(0, +) / Double(results.count)
        let best = results.map(\.percentage).max() ?? 0

        return HStack(spacing: 12) {
            StatCard(value: "\(results.count)", label: "Quizzes Taken", icon: "checkmark.circle", color: .blue)
            StatCard(value: "\(Int(avg))%", label: "Average Score", icon: "chart.line.uptrend.xyaxis", color: .orange)
            StatCard(value: "\(Int(best))%", label: "Best Score", icon: "trophy.fill", color: .yellow)
        }
    }

    // MARK: - Score Chart

    private var scoreChart: some View {
        // Only show the last 10 results, oldest first so the line reads left-to-right
        let recent = Array(results.prefix(10).reversed())

        return VStack(alignment: .leading, spacing: 12) {
            Text("Recent Quiz Scores")
                .font(.headline)

            // Chart is a SwiftUI view that takes a data array and a content closure.
            // This is very similar to Recharts: <LineChart data={data}><Line .../></LineChart>
            Chart(recent.indices, id: \.self) { index in
                let result = recent[index]

                // LineMark draws a connected line between points
                LineMark(
                    x: .value("Quiz", index + 1),
                    y: .value("Score", result.percentage)
                )
                .foregroundStyle(.blue)
                .interpolationMethod(.catmullRom) // Smooth curve between points

                // PointMark draws a dot at each data point
                PointMark(
                    x: .value("Quiz", index + 1),
                    y: .value("Score", result.percentage)
                )
                .foregroundStyle(result.passed ? .green : .red)
            }
            // RuleMark draws a horizontal reference line — the 80% pass threshold
            .chartOverlay { _ in
                GeometryReader { geo in
                    Rectangle()
                        .fill(Color.green.opacity(0.1))
                        .frame(height: geo.size.height * 0.2) // top 20% = above 80%
                        .frame(maxHeight: .infinity, alignment: .top)
                }
            }
            .chartYScale(domain: 0...100)
            .chartYAxis {
                AxisMarks(values: [0, 50, 80, 100]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let v = value.as(Int.self) {
                            Text("\(v)%")
                                .font(.caption2)
                        }
                    }
                }
            }
            .chartXAxis(.hidden)
            .frame(height: 180)
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Category Breakdown

    private var categoryBreakdown: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Study Progress")
                .font(.headline)

            ForEach(categories) { category in
                HStack(spacing: 12) {
                    Image(systemName: category.icon)
                        .foregroundStyle(Color(hex: category.colorHex))
                        .frame(width: 24)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(category.name)
                                .font(.subheadline)
                            Spacer()
                            Text("\(category.learnedCount)/\(category.rules.count)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        SwiftUI.ProgressView(value: category.progress)
                            .tint(Color(hex: category.colorHex))
                    }
                }
                .padding()
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    // MARK: - Recent Results

    private var recentResults: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quiz History")
                .font(.headline)

            ForEach(results) { result in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(result.categoryName)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text(result.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(result.score)/\(result.totalQuestions)")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Text(result.passed ? "Passed" : "Failed")
                            .font(.caption)
                            .foregroundStyle(result.passed ? .green : .red)
                    }
                }
                .padding()
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

// MARK: - StatCard

struct StatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    ProgressView()
        .modelContainer(for: [Category.self, RoadRule.self, QuizResult.self], inMemory: true)
}
