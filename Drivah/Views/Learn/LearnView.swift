//
//  LearnView.swift
//  Drivah
//

import SwiftUI
import SwiftData

struct LearnView: View {

    enum Tab: String, CaseIterable { case lessons = "Lessons", study = "Study" }
    @State private var tab: Tab = .lessons

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $tab) {
                    ForEach(Tab.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 10)
                .background(Color(.systemBackground))

                Divider()

                switch tab {
                case .lessons: lessonsGrid
                case .study:   embeddedStudy
                }
            }
            .navigationTitle(tab == .lessons ? "Learn" : "Study")
            .navigationDestination(for: Lesson.self)   { LessonDetailView(lesson: $0) }
            .navigationDestination(for: Category.self)  { FlashcardView(category: $0) }
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }

    // MARK: - Lessons grid

    private var lessonsGrid: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                ForEach(Lesson.all) { lesson in
                    NavigationLink(value: lesson) {
                        LessonCard(lesson: lesson)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
    }

    // MARK: - Embedded study category list

    private var embeddedStudy: EmbeddedStudyList { EmbeddedStudyList() }
}

// Separate struct needed so @Query works — SwiftData requires
// @Query to live in a View body, not an inline closure.
private struct EmbeddedStudyList: View {
    @Query(sort: \Category.order) private var categories: [Category]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Pick a category to study")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                ForEach(categories) { category in
                    NavigationLink(value: category) {
                        StudyCategoryRow(category: category)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical)
        }
    }
}

// MARK: - Lesson card

private struct LessonCard: View {
    let lesson: Lesson

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: lesson.colorHex).opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: lesson.icon)
                    .font(.title3)
                    .foregroundStyle(Color(hex: lesson.colorHex))
            }
            Text(lesson.title)
                .font(.headline)
                .foregroundStyle(.primary)
            Text("\(lesson.readMinutes) min read")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    LearnView()
        .modelContainer(for: [Category.self, RoadRule.self], inMemory: true)
}
