//
//  SignDetailView.swift
//  Drivah
//

import SwiftUI

struct SignDetailView: View {
    let sign: RoadSign

    // @Namespace creates a matched geometry namespace — used to coordinate
    // the hero animation between the grid thumbnail and this detail view.
    // Think of it like a shared animation ID between two elements in React.
    @Namespace private var animation

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Large sign badge
                SignBadgeView(sign: sign, size: 160)
                    .padding(.top, 32)
                    // .shadow on a custom Shape applies to its path, not a bounding box
                    .shadow(color: .black.opacity(0.12), radius: 16, x: 0, y: 8)

                // Category pill
                Label(sign.category.rawValue, systemImage: sign.category.icon)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(sign.category.color)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(sign.category.color.opacity(0.12))
                    .clipShape(Capsule())

                // Description card
                infoCard(title: "What it means", icon: "text.alignleft") {
                    Text(sign.description)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                // Tip card
                infoCard(title: "SGI Test Tip", icon: "lightbulb.fill") {
                    Text(sign.tip)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                // Shape callout
                infoCard(title: "Shape", icon: "pentagon") {
                    HStack {
                        Text(shapeDescription)
                            .font(.body)
                            .foregroundStyle(.secondary)
                        Spacer()
                        SignBadgeView(sign: sign, size: 36)
                    }
                }
            }
            .padding()
        }
        .navigationTitle(sign.name)
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Info Card

    // @ViewBuilder on the content parameter lets us pass any SwiftUI view block.
    private func infoCard<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(.primary)

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var shapeDescription: String {
        switch sign.appearance.shape {
        case .octagon:          return "Eight-sided (octagon) — reserved exclusively for Stop signs worldwide."
        case .invertedTriangle: return "Inverted triangle — reserved exclusively for Yield signs."
        case .diamond:          return "Diamond — used only for warning signs in Canada."
        case .rectangle:        return "Rectangle — used for regulatory and information signs."
        case .circle:           return "Circle — used for prohibition and railway signs."
        case .pentagon:         return "Pentagon (point up) — reserved exclusively for school zone signs."
        }
    }
}

#Preview {
    NavigationStack {
        SignDetailView(sign: RoadSign.all[0])
    }
}
