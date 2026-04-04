//
//  FlashcardView.swift
//  Drivah
//

import SwiftUI
import SwiftData

struct FlashcardView: View {
    let category: Category

    // @Environment(\.modelContext) gives us the SwiftData context for saving changes.
    // This is like useContext(DatabaseContext) in React — it's injected from the top
    // of the tree by .modelContainer() in DrivahApp.
    @Environment(\.modelContext) private var modelContext

    @State private var currentIndex: Int = 0
    @State private var isFlipped: Bool = false

    // dragOffset tracks how far the user has dragged the card horizontally.
    // It's a CGSize (width + height) but we only use the width for left/right swipes.
    @State private var dragOffset: CGSize = .zero

    private var rules: [RoadRule] { category.rules }
    private var currentRule: RoadRule? { rules.isEmpty ? nil : rules[currentIndex] }

    var body: some View {
        VStack(spacing: 24) {
            progressHeader
            Spacer()

            if let rule = currentRule {
                flashcard(for: rule)
                    // DragGesture tracks touch movement. minimumDistance prevents it
                    // firing on taps (which we use for flipping).
                    .gesture(
                        DragGesture(minimumDistance: 20)
                            .onChanged { value in
                                // Only allow horizontal drag, resist vertical movement
                                dragOffset = CGSize(width: value.translation.width, height: 0)
                            }
                            .onEnded { value in
                                handleSwipe(translation: value.translation.width)
                            }
                    )
                    // .offset moves the view visually without affecting layout —
                    // like CSS `transform: translateX()`.
                    .offset(dragOffset)
                    // Animate the drag offset back to zero when released
                    .animation(.interactiveSpring(), value: dragOffset)
            }

            Spacer()
            controls
        }
        .padding()
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.inline)
        // Reset flip state when the index changes so the new card starts face-up
        .onChange(of: currentIndex) { _, _ in
            isFlipped = false
        }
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

    // MARK: - Flashcard

    private func flashcard(for rule: RoadRule) -> some View {
        ZStack {
            // Front face — question
            cardFace(content: {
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
                    Text(rule.question)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)
                    Text("Tap to reveal answer")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }, color: category.colorHex)
            // Hide the front when flipped — rotation past 90° would show it mirrored
            .opacity(isFlipped ? 0 : 1)

            // Back face — answer + explanation
            cardFace(content: {
                VStack(spacing: 16) {
                    Text(rule.answer)
                        .font(.title2)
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
                    .frame(maxHeight: 120)
                }
            }, color: category.colorHex)
            // The back is pre-rotated 180° so when the whole card rotates to 180°
            // it appears the right way around — the standard card flip technique.
            .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
            .opacity(isFlipped ? 1 : 0)
        }
        // This single rotation drives the entire flip animation.
        // rotation3DEffect is like CSS `rotateY()`.
        .rotation3DEffect(
            .degrees(isFlipped ? 180 : 0),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.3
        )
        .onTapGesture {
            withAnimation(.spring(duration: 0.5)) {
                isFlipped.toggle()
            }
        }
    }

    // A generic card face builder — takes any SwiftUI content via a @ViewBuilder closure.
    // @ViewBuilder is the same mechanism SwiftUI uses for `var body: some View`.
    // It lets you pass a block of views as a parameter, like React children.
    private func cardFace<Content: View>(
        @ViewBuilder content: () -> Content,
        color: String
    ) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)

            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(hex: color).opacity(0.3), lineWidth: 1.5)

            content()
                .padding(24)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 340)
    }

    // MARK: - Controls

    private var controls: some View {
        HStack(spacing: 20) {
            // Previous
            Button {
                navigate(by: -1)
            } label: {
                Image(systemName: "chevron.left.circle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(currentIndex == 0 ? .tertiary : .secondary)
            }
            .disabled(currentIndex == 0)

            Spacer()

            // Mark as learned / unlearned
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

            // Next
            Button {
                navigate(by: 1)
            } label: {
                Image(systemName: "chevron.right.circle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(currentIndex == rules.count - 1 ? .tertiary : .secondary)
            }
            .disabled(currentIndex == rules.count - 1)
        }
    }

    // MARK: - Actions

    private func navigate(by offset: Int) {
        let next = currentIndex + offset
        guard next >= 0 && next < rules.count else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            currentIndex = next
            dragOffset = .zero
        }
    }

    private func handleSwipe(translation: CGFloat) {
        let threshold: CGFloat = 80
        if translation < -threshold {
            navigate(by: 1)   // swipe left → next
        } else if translation > threshold {
            navigate(by: -1)  // swipe right → previous
        }
        withAnimation(.spring()) {
            dragOffset = .zero
        }
    }

    private func toggleLearned(rule: RoadRule) {
        // withAnimation wraps a state change to animate its visual consequences.
        // Any view that depends on `rule.isLearned` will animate the transition.
        withAnimation {
            rule.isLearned.toggle()
            // SwiftData tracks changes automatically on @Model objects.
            // try? save() flushes those changes to disk immediately.
            try? modelContext.save()
        }
    }
}

#Preview {
    // Previews can be constructed with in-memory containers so you never need
    // a running simulator to see UI changes — like Storybook for iOS.
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Category.self, RoadRule.self, configurations: config)

    let category = Category(name: "Speed Limits", icon: "speedometer", colorHex: "#E74C3C", order: 0)
    category.rules = [
        RoadRule(
            question: "What is the default speed limit in a residential area?",
            answer: "50 km/h",
            explanation: "Unless posted otherwise, the default speed limit in residential areas is 50 km/h.",
            choices: ["40 km/h", "50 km/h", "60 km/h", "70 km/h"]
        )
    ]
    container.mainContext.insert(category)

    return NavigationStack {
        FlashcardView(category: category)
    }
    .modelContainer(container)
}
