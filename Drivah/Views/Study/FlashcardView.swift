//
//  FlashcardView.swift
//  Drivah
//

import SwiftUI
import SwiftData

struct FlashcardView: View {
    let category: Category

    @Environment(\.modelContext) private var modelContext

    @State private var currentIndex: Int = 0

    // isFlipped is now a dictionary keyed by rule index so each card remembers
    // its own flip state independently as you swipe back and forth.
    @State private var flippedStates: [Int: Bool] = [:]

    private var rules: [RoadRule] { category.rules }
    private var currentRule: RoadRule? { rules.isEmpty ? nil : rules[currentIndex] }
    private var isFlipped: Bool { flippedStates[currentIndex] ?? false }

    var body: some View {
        VStack(spacing: 24) {
            progressHeader
                .padding(.horizontal)

            // TabView with .page style gives us native iOS swipe-between-pages behaviour
            // for free — the same control used in onboarding flows and image galleries.
            // It handles the gesture, the snap physics, and the scroll indicator.
            // Binding to $currentIndex keeps our state in sync with what page is visible.
            TabView(selection: $currentIndex) {
                ForEach(rules.indices, id: \.self) { index in
                    flashcard(for: rules[index], index: index)
                        .tag(index)
                        // Padding inside the TabView creates the "peek at next card" effect
                        .padding(.horizontal)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            // Without this, TabView fills the whole screen.
            // We constrain its height so controls sit below it.
            .frame(height: 380)

            pageIndicator
            controls
                .padding(.horizontal)
        }
        .padding(.vertical)
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Progress Header

    private var progressHeader: some View {
        VStack(spacing: 8) {
            HStack {
                Text("\(currentIndex + 1) of \(rules.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                if let rule = currentRule, rule.isLearned {
                    Label("Learned", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }
            SwiftUI.ProgressView(value: Double(currentIndex + 1), total: Double(rules.count))
                .tint(Color(hex: category.colorHex))
        }
    }

    // MARK: - Page Indicator

    // A custom dot indicator since we hid the default one (indexDisplayMode: .never).
    // The default one is white-on-white in light mode — easier to build our own.
    private var pageIndicator: some View {
        HStack(spacing: 6) {
            ForEach(rules.indices, id: \.self) { index in
                Capsule()
                    .fill(index == currentIndex
                          ? Color(hex: category.colorHex)
                          : Color(hex: category.colorHex).opacity(0.25))
                    .frame(width: index == currentIndex ? 20 : 6, height: 6)
                    .animation(.spring(duration: 0.3), value: currentIndex)
            }
        }
    }

    // MARK: - Flashcard

    private func flashcard(for rule: RoadRule, index: Int) -> some View {
        let flipped = flippedStates[index] ?? false

        return ZStack {
            // Front face — shows sign image if available, otherwise plain text
            cardFace {
                VStack(spacing: 16) {
                    if rule.isSaskatoonSpecific {
                        Label("Saskatoon", systemImage: "mappin.circle.fill")
                            .font(.caption)
                            .foregroundStyle(Color(hex: category.colorHex))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color(hex: category.colorHex).opacity(0.1))
                            .clipShape(Capsule())
                    }

                    if let imageName = rule.imageName {
                        // Sign image card — image is the primary content
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 140)
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)

                        Text(rule.question)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    } else {
                        // Text-only card
                        Text(rule.question)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .multilineTextAlignment(.center)
                    }

                    Text("Tap to reveal answer")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .opacity(flipped ? 0 : 1)

            // Back face
            cardFace {
                VStack(spacing: 12) {
                    if let imageName = rule.imageName {
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 64)
                            .opacity(0.6)
                    }

                    Text(rule.answer)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(Color(hex: category.colorHex))
                        .multilineTextAlignment(.center)

                    Divider()

                    ScrollView {
                        Text(rule.explanation)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxHeight: 110)
                }
            }
            .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
            .opacity(flipped ? 1 : 0)
        }
        .rotation3DEffect(
            .degrees(flipped ? 180 : 0),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.3
        )
        .onTapGesture {
            withAnimation(.spring(duration: 0.5)) {
                flippedStates[index] = !flipped
            }
        }
    }

    private func cardFace<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)

            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(hex: category.colorHex).opacity(0.3), lineWidth: 1.5)

            content()
                .padding(24)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 340)
    }

    // MARK: - Controls

    private var controls: some View {
        HStack(spacing: 20) {
            Button {
                withAnimation { currentIndex = max(0, currentIndex - 1) }
            } label: {
                Image(systemName: "chevron.left.circle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(currentIndex == 0 ? .tertiary : .secondary)
            }
            .disabled(currentIndex == 0)

            Spacer()

            if let rule = currentRule {
                Button {
                    toggleLearned(rule: rule)
                } label: {
                    Label(
                        rule.isLearned ? "Unmark" : "Mark Learned",
                        systemImage: rule.isLearned ? "checkmark.circle.fill" : "circle"
                    )
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(rule.isLearned ? .green : Color(hex: category.colorHex))
                }
            }

            Spacer()

            Button {
                withAnimation { currentIndex = min(rules.count - 1, currentIndex + 1) }
            } label: {
                Image(systemName: "chevron.right.circle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(currentIndex == rules.count - 1 ? .tertiary : .secondary)
            }
            .disabled(currentIndex == rules.count - 1)
        }
    }

    // MARK: - Actions

    private func toggleLearned(rule: RoadRule) {
        withAnimation {
            rule.isLearned.toggle()
            try? modelContext.save()
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Category.self, RoadRule.self, configurations: config)

    let category = Category(name: "Speed Limits", icon: "speedometer", colorHex: "#E74C3C", order: 0)
    category.rules = [
        RoadRule(
            question: "What is the default speed limit in a residential area?",
            answer: "50 km/h",
            explanation: "Unless posted otherwise, the default speed limit in residential areas is 50 km/h.",
            choices: ["40 km/h", "50 km/h", "60 km/h", "70 km/h"]
        ),
        RoadRule(
            question: "What is the speed limit in a school zone?",
            answer: "30 km/h",
            explanation: "School zones in Saskatchewan reduce to 30 km/h when children are present.",
            choices: ["20 km/h", "30 km/h", "40 km/h", "50 km/h"]
        )
    ]
    container.mainContext.insert(category)

    return NavigationStack {
        FlashcardView(category: category)
    }
    .modelContainer(container)
}
