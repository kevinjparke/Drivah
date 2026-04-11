//
//  LessonDetailView.swift
//  Drivah
//

import SwiftUI

struct LessonDetailView: View {
    let lesson: Lesson

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ForEach(lesson.sections) { section in
                    SectionBlock(section: section, accent: Color(hex: lesson.colorHex))
                }
            }
            .padding()
        }
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.large)
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }
}

// MARK: - Section block

private struct SectionBlock: View {
    let section: LessonSection
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let heading = section.heading {
                Text(heading)
                    .font(.headline)
                    .foregroundStyle(accent)
            }

            // Parse body lines: • = bullet, ★ = callout, else plain text
            ForEach(Array(section.body.components(separatedBy: "\n").enumerated()), id: \.offset) { _, line in
                if line.hasPrefix("• ") {
                    BulletRow(text: String(line.dropFirst(2)), accent: accent)
                } else if line.hasPrefix("★ ") {
                    CalloutRow(text: String(line.dropFirst(2)), accent: accent)
                } else if !line.isEmpty {
                    Text(line)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            // Inline sign images
            if !section.signs.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(section.signs, id: \.self) { name in
                            if let img = UIImage(named: name) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 60, height: 60)
                                    .padding(8)
                                    .background(Color(.systemGray6))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

private struct BulletRow: View {
    let text: String
    let accent: Color
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle().fill(accent).frame(width: 5, height: 5).padding(.top, 7)
            Text(text).font(.subheadline).fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct CalloutRow: View {
    let text: String
    let accent: Color
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "lightbulb.fill").foregroundStyle(accent).font(.caption)
            Text(text).font(.subheadline).fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(accent.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    NavigationStack {
        LessonDetailView(lesson: .speedLimits)
    }
}
