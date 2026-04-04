//
//  StudyView.swift
//  Drivah
//

import SwiftUI
import SwiftData

struct StudyView: View {

    @Query(sort: \Category.order) private var categories: [Category]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Pick a category to study")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)

                    ForEach(categories) { category in
                        // NavigationLink with a `value` is the modern API (iOS 16+).
                        // Instead of embedding the destination directly, we push a value
                        // onto the NavigationStack and let .navigationDestination handle
                        // the routing — equivalent to React Router's <Route> declarations
                        // being separate from your <Link> components.
                        NavigationLink(value: category) {
                            StudyCategoryRow(category: category)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Study")
            .navigationDestination(for: Category.self) { category in
                FlashcardView(category: category)
            }
        }
    }
}

// MARK: - StudyCategoryRow

struct StudyCategoryRow: View {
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
                HStack(spacing: 4) {
                    Text("\(category.rules.count) cards")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if category.learnedCount > 0 {
                        Text("·")
                            .foregroundStyle(.secondary)
                        Text("\(category.learnedCount) learned")
                            .font(.caption)
                            .foregroundStyle(Color(hex: category.colorHex))
                    }
                }
            }

            Spacer()

            // Progress ring — drawn with two overlapping Circles.
            // .trim(from:to:) clips the stroke to a fraction of the circumference.
            // This is the SwiftUI equivalent of an SVG stroke-dashoffset technique.
            ZStack {
                Circle()
                    .stroke(Color(hex: category.colorHex).opacity(0.2), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: category.progress)
                    .stroke(Color(hex: category.colorHex), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int(category.progress * 100))%")
                    .font(.system(size: 10, weight: .semibold))
            }
            .frame(width: 40, height: 40)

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
    StudyView()
        .modelContainer(for: [Category.self, RoadRule.self], inMemory: true)
}
