//
//  SignsReferenceView.swift
//  Drivah
//

import SwiftUI

struct SignsReferenceView: View {

    @State private var selectedCategory: SignCategory = .regulatory
    @State private var searchText: String = ""

    // Filtered signs based on selected category and search query.
    // This is a pure computed property — no state needed, it re-computes
    // whenever selectedCategory or searchText changes.
    private var filteredSigns: [RoadSign] {
        let byCat = RoadSign.byCategory(selectedCategory)
        guard !searchText.isEmpty else { return byCat }
        return byCat.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.description.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                categoryPicker
                    .padding(.horizontal)
                    .padding(.bottom, 8)

                ScrollView {
                    // Category header
                    categoryHeader
                        .padding(.horizontal)
                        .padding(.bottom, 8)

                    // Sign grid
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 100), spacing: 16)],
                        spacing: 20
                    ) {
                        ForEach(filteredSigns) { sign in
                            NavigationLink(value: sign) {
                                SignGridCell(sign: sign)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .navigationTitle("Road Signs")
            // .searchable adds a native iOS search bar — no custom TextField needed.
            // The binding syncs the text automatically.
            .searchable(text: $searchText, prompt: "Search signs")
            .navigationDestination(for: RoadSign.self) { sign in
                SignDetailView(sign: sign)
            }
        }
    }

    // MARK: - Category Picker

    // A segmented-style custom tab row — more visual than the default
    // Picker with .segmented style since we want icons.
    private var categoryPicker: some View {
        HStack(spacing: 8) {
            ForEach(SignCategory.allCases) { category in
                Button {
                    withAnimation(.spring(duration: 0.3)) {
                        selectedCategory = category
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: category.icon)
                            .font(.caption)
                        Text(category.rawValue)
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        selectedCategory == category
                        ? category.color
                        : Color(.systemGray5)
                    )
                    .foregroundStyle(
                        selectedCategory == category ? .white : .primary
                    )
                    .clipShape(Capsule())
                    // .animation on the individual view animates its own properties
                    .animation(.spring(duration: 0.3), value: selectedCategory)
                }
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Category Header

    private var categoryHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(selectedCategory.rawValue)
                    .font(.headline)
                Text(selectedCategory.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(filteredSigns.count) signs")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - SignGridCell

struct SignGridCell: View {
    let sign: RoadSign

    var body: some View {
        VStack(spacing: 8) {
            SignBadgeView(sign: sign, size: 72)
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
            Text(sign.name)
                .font(.caption)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .foregroundStyle(.primary)
                .lineLimit(2)
                .frame(width: 80)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// Make RoadSign conform to Hashable so NavigationLink(value:) works.
// Since all stored properties are already Hashable (UUID, String, etc.),
// we just need to declare conformance and Swift synthesizes it.
extension RoadSign: Hashable {
    static func == (lhs: RoadSign, rhs: RoadSign) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

#Preview {
    SignsReferenceView()
}
