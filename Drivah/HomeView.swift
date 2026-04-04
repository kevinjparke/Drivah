//
//  HomeView.swift
//  Drivah
//

import SwiftUI
import SwiftData

struct HomeView: View {

    // @Query is SwiftData's reactive data fetcher.
    // Think of it like a live useEffect + useState combo that watches the database
    // and re-renders the view any time the underlying data changes.
    // The sort order here mirrors the `order` property we set on each Category.
    @Query(sort: \Category.order) private var categories: [Category]

    var body: some View {
        // NavigationStack is the modern replacement for NavigationView (deprecated in iOS 16).
        // It manages a push/pop navigation stack — equivalent to React Router's nested routes.
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    welcomeHeader
                    overallProgress
                    categoryGrid
                }
                .padding()
            }
            .navigationTitle("Drivah")
        }
    }

    // MARK: - Subviews
    // Breaking the body into private computed properties keeps each section readable.
    // This is the SwiftUI equivalent of extracting small React components,
    // except these don't need their own file — they're scoped to this view.

    private var welcomeHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Welcome to Drivah")
                .font(.title2)
                .fontWeight(.bold)
            Text("Learn Saskatchewan road rules")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var overallProgress: some View {
        let totalRules = categories.reduce(0) { $0 + $1.rules.count }
        let learnedRules = categories.reduce(0) { $0 + $1.learnedCount }
        let progress = totalRules > 0 ? Double(learnedRules) / Double(totalRules) : 0

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Overall Progress")
                    .font(.headline)
                Spacer()
                Text("\(learnedRules) / \(totalRules)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            // ProgressView with a `value` renders as a progress bar.
            // The name clash with our tab's ProgressView is resolved by the Tab enum —
            // SwiftUI's built-in ProgressView is unambiguous here.
            SwiftUI.ProgressView(value: progress)
                .tint(.blue)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var categoryGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Categories")
                .font(.headline)

            // LazyVGrid renders items in a grid, creating rows lazily as they scroll
            // into view — like a virtualized list in React. `adaptive` columns means
            // SwiftUI calculates how many columns fit given a minimum item width.
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 12) {
                ForEach(categories) { category in
                    CategoryCard(category: category)
                }
            }
        }
    }
}

// MARK: - CategoryCard

// Extracted into its own struct so it's reusable and testable in isolation.
struct CategoryCard: View {
    let category: Category

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: category.icon)
                    .font(.title2)
                    .foregroundStyle(Color(hex: category.colorHex))
                Spacer()
                Text("\(Int(category.progress * 100))%")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
            }

            Text(category.name)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(2)

            SwiftUI.ProgressView(value: category.progress)
                .tint(Color(hex: category.colorHex))

            Text("\(category.learnedCount) of \(category.rules.count) learned")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [Category.self, RoadRule.self], inMemory: true)
}
