//
//  QuizSessionView.swift
//  Drivah
//

import SwiftUI
import SwiftData

// This enum models the quiz as a state machine — each case represents a
// distinct phase of the UI. This is a very common Swift pattern.
// Think of it like a union type in TypeScript: type QuizPhase = "question" | "feedback" | "results"
// except Swift enums can carry associated values (typed payloads) per case.
// Equatable conformance is synthesized automatically by Swift when all
// associated values also conform to Equatable (Bool does).
// This is required anywhere we compare phase with == or pass it as a `value:`
// to an animation modifier like .symbolEffect.
enum QuizPhase: Equatable {
    case question
    case feedback(correct: Bool)
    case results
}

struct QuizSessionView: View {
    let category: Category

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss  // Equivalent to useNavigate() / router.back()

    // The entire quiz state lives here. Because QuizPhase is an enum,
    // the compiler forces us to handle every possible state in the UI.
    @State private var phase: QuizPhase = .question
    @State private var currentIndex: Int = 0
    @State private var score: Int = 0
    @State private var selectedChoice: String? = nil

    // Shuffle the rules once when the view is created so each quiz session
    // has a different order. This is computed lazily the first time it's accessed.
    private var shuffledRules: [RoadRule]

    init(category: Category) {
        self.category = category
        self.shuffledRules = category.rules.shuffled()
    }

    private var currentRule: RoadRule? {
        guard currentIndex < shuffledRules.count else { return nil }
        return shuffledRules[currentIndex]
    }

    private var shuffledChoices: [String] {
        currentRule?.choices.shuffled() ?? []
    }

    var body: some View {
        VStack(spacing: 0) {
            // Swift's `switch` on an enum is exhaustive — the compiler errors if you
            // miss a case. This is the key advantage over a JS if/else chain.
            switch phase {
            case .question:
                if let rule = currentRule {
                    questionView(rule: rule)
                }
            case .feedback(let correct):
                if let rule = currentRule {
                    feedbackView(rule: rule, correct: correct)
                }
            case .results:
                resultsView
            }
        }
        .navigationTitle("Quiz")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(phase == .results ? false : true)
    }

    // MARK: - Question View

    private func questionView(rule: RoadRule) -> some View {
        VStack(spacing: 24) {
            // Progress bar
            VStack(spacing: 8) {
                HStack {
                    Text("Question \(currentIndex + 1) of \(shuffledRules.count)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("Score: \(score)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                SwiftUI.ProgressView(value: Double(currentIndex), total: Double(shuffledRules.count))
                    .tint(Color(hex: category.colorHex))
            }
            .padding(.horizontal)
            .padding(.top)

            // Question card — shows sign image when available, otherwise text
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.regularMaterial)
                    .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)

                VStack(spacing: 12) {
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
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 130)
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        Text(rule.question)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    } else {
                        Text(rule.question)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(24)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 160)
            .padding(.horizontal)

            // Answer choices
            VStack(spacing: 12) {
                ForEach(shuffledChoices, id: \.self) { choice in
                    ChoiceButton(
                        text: choice,
                        state: .neutral,
                        action: { handleAnswer(choice: choice, rule: rule) }
                    )
                }
            }
            .padding(.horizontal)

            Spacer()
        }
    }

    // MARK: - Feedback View

    private func feedbackView(rule: RoadRule, correct: Bool) -> some View {
        VStack(spacing: 24) {
            Spacer()

            // Result banner
            VStack(spacing: 12) {
                Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(correct ? .green : .red)
                    // .symbolEffect animates SF Symbols — bounce plays a spring animation
                    // on the icon. This API is iOS 17+.
                    .symbolEffect(.bounce, value: phase)

                Text(correct ? "Correct!" : "Not quite")
                    .font(.title2)
                    .fontWeight(.bold)
            }

            // Show the correct answer and explanation
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.regularMaterial)
                    .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)

                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Correct answer")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(rule.answer)
                                .font(.headline)
                                .foregroundStyle(Color(hex: category.colorHex))
                        }
                        Spacer()
                        if let imageName = rule.imageName {
                            Image(imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 56, height: 56)
                        }
                    }

                    Divider()

                    Text(rule.explanation)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(20)
            }
            .padding(.horizontal)

            Spacer()

            Button {
                advanceQuiz()
            } label: {
                Text(currentIndex + 1 < shuffledRules.count ? "Next Question" : "See Results")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: category.colorHex))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }

    // MARK: - Results View

    private var resultsView: some View {
        ScrollView {
            VStack(spacing: 28) {
                Spacer().frame(height: 20)

                // Score circle
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.15), lineWidth: 12)
                    Circle()
                        .trim(from: 0, to: Double(score) / Double(shuffledRules.count))
                        .stroke(
                            scoreColor,
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(duration: 1.0), value: score)

                    VStack(spacing: 4) {
                        Text("\(score)/\(shuffledRules.count)")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("\(Int(Double(score) / Double(shuffledRules.count) * 100))%")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 160, height: 160)

                VStack(spacing: 6) {
                    Text(resultHeadline)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(score >= Int(Double(shuffledRules.count) * 0.8)
                         ? "SGI requires 80% to pass the knowledge test"
                         : "Keep studying — you'll get there")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                // Action buttons
                VStack(spacing: 12) {
                    Button {
                        restartQuiz()
                    } label: {
                        Text("Try Again")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(hex: category.colorHex))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    Button {
                        dismiss()
                    } label: {
                        Text("Back to Categories")
                            .font(.headline)
                            .foregroundStyle(Color(hex: category.colorHex))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(hex: category.colorHex).opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(.horizontal)
            }
            .padding()
        }
    }

    // MARK: - Helpers

    private var scoreColor: Color {
        let pct = Double(score) / Double(shuffledRules.count)
        if pct >= 0.8 { return .green }
        if pct >= 0.5 { return .orange }
        return .red
    }

    private var resultHeadline: String {
        let pct = Double(score) / Double(shuffledRules.count)
        if pct >= 0.8 { return "You passed!" }
        if pct >= 0.5 { return "Almost there" }
        return "Keep practising"
    }

    private func handleAnswer(choice: String, rule: RoadRule) {
        let correct = choice == rule.answer
        if correct { score += 1 }
        selectedChoice = choice
        withAnimation(.spring()) {
            phase = .feedback(correct: correct)
        }
    }

    private func advanceQuiz() {
        if currentIndex + 1 < shuffledRules.count {
            withAnimation(.easeInOut(duration: 0.25)) {
                currentIndex += 1
                selectedChoice = nil
                phase = .question
            }
        } else {
            saveResult()
            withAnimation(.spring()) {
                phase = .results
            }
        }
    }

    private func saveResult() {
        let result = QuizResult(
            score: score,
            totalQuestions: shuffledRules.count,
            categoryName: category.name
        )
        modelContext.insert(result)
        try? modelContext.save()
    }

    private func restartQuiz() {
        withAnimation {
            currentIndex = 0
            score = 0
            selectedChoice = nil
            phase = .question
        }
    }
}

// MARK: - ChoiceButton

// A standalone reusable button for answer choices.
// Keeping it separate means QuizSessionView stays focused on orchestration,
// not rendering details — the single responsibility principle.
enum ChoiceState { case neutral, correct, wrong }

struct ChoiceButton: View {
    let text: String
    let state: ChoiceState
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding()
                .background(backgroundColor)
                .foregroundStyle(foregroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderColor, lineWidth: 1.5)
                )
        }
    }

    private var backgroundColor: Color {
        switch state {
        case .neutral: return Color(.systemBackground)
        case .correct: return .green.opacity(0.1)
        case .wrong:   return .red.opacity(0.1)
        }
    }

    private var foregroundColor: Color {
        switch state {
        case .neutral: return .primary
        case .correct: return .green
        case .wrong:   return .red
        }
    }

    private var borderColor: Color {
        switch state {
        case .neutral: return Color(.systemGray4)
        case .correct: return .green
        case .wrong:   return .red
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Category.self, RoadRule.self, QuizResult.self, configurations: config)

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
        QuizSessionView(category: category)
    }
    .modelContainer(container)
}
