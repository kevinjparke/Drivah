//
//  QuizView.swift
//  Drivah
//

import SwiftUI
import SwiftData

struct QuizView: View {

    @Query(sort: \Category.order) private var categories: [Category]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Choose a category to be quizzed on")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)

                    ForEach(categories) { category in
                        NavigationLink(value: category) {
                            QuizCategoryRow(category: category)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Quiz")
            .navigationDestination(for: Category.self) { category in
                QuizSessionView(category: category)
            }
        }
    }
}

// MARK: - QuizCategoryRow

struct QuizCategoryRow: View {
    let category: Category

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: category.colorHex).opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: category.icon)
                    .font(.title3)
                    .foregroundStyle(Color(hex: category.colorHex))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(category.name)
                    .font(.headline)
                Text("\(category.rules.count) questions")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal)
    }
}

#Preview {
    QuizView()
        .modelContainer(for: [Category.self, RoadRule.self], inMemory: true)
}
