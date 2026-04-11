//
//  OnboardingView.swift
//  Drivah
//

import SwiftUI

// MARK: - Step enum
//
// Each case is one screen in the questionnaire.
// We store steps in an array (acting as a navigation stack) so the back
// button can pop back to the previous question — same idea as a browser's
// history stack or React Router's useNavigate(-1).
enum OnboardingStep: Hashable {
    case situation          // Q1: first-time / Canadian transfer / international / upgrade
    case age                // Q2a: under 16 / 16-17 / 18+
    case vehicleType        // Q3a: car / motorcycle / commercial
    case canadianValid      // Q2b: license valid or expired
    case intlOrigin         // Q2c: USA / reciprocal country / other
    case drivingExperience  // Q3c: years of driving experience
    case skResidency        // Q4c: < 90 days / > 90 days in SK (reciprocal only)
    case upgradeType        // Q2d: motorcycle / commercial
    case result             // Final screen — shows the recommendation
}

// MARK: - Routing
//
// All branching logic lives in one pure function.
// Previously each answer card carried its own hardcoded `next` step, which
// broke as soon as a step needed to know *two* prior answers to decide where
// to go (e.g. drivingExperience → residency for reciprocal, result for others).
// Centralising here means the questionnaire's logic is readable in one place.
private func nextStep(from step: OnboardingStep, answer: String, answers: [String: String]) -> OnboardingStep {
    switch step {
    case .situation:
        switch answer {
        case "new":            return .age
        case "canadian":       return .canadianValid
        case "international":  return .intlOrigin
        case "upgrade":        return .upgradeType
        default:               return .result
        }
    case .age:
        return answer == "under16" ? .result : .vehicleType
    case .vehicleType:
        return .result
    case .canadianValid:
        return .result
    case .intlOrigin:
        return .drivingExperience   // always ask experience before branching
    case .drivingExperience:
        // Reciprocal-country drivers still need to answer the residency question.
        // Non-reciprocal drivers go straight to their result.
        return answers["intlOrigin"] == "other" ? .result : .skResidency
    case .skResidency:
        return .result
    case .upgradeType:
        return .result
    case .result:
        return .result
    }
}

// MARK: - Recommendation model
//
// A plain struct (value type) that carries everything needed to render the
// result screen. Computed from the user's answers by a pure function —
// no side effects, which makes it easy to test in isolation.
struct LicenseRecommendation {
    let headline: String
    let licenseClass: String
    let icon: String
    let accentColor: Color
    let summary: String
    let steps: [String]
    let restrictions: [String]
    let timeline: String?
}

// MARK: - Main view

struct OnboardingView: View {

    // @AppStorage wraps UserDefaults in a @State-like property.
    // Any write to `hasCompletedOnboarding` immediately persists to disk.
    // This is equivalent to localStorage.setItem() in JavaScript, but
    // it re-renders the view reactively when the value changes —
    // which is what dismisses this screen and reveals the main app.
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    // The navigation stack. We start at the first question.
    // `stepStack.last` is always the currently visible question.
    // Tapping an answer pushes the next step; tapping Back pops.
    @State private var stepStack: [OnboardingStep] = [.situation]

    // Stores the user's answer to each question, keyed by step name.
    // e.g. ["situation": "international", "intlOrigin": "other", "drivingExperience": "over10"]
    @State private var answers: [String: String] = [:]

    // Controls slide direction so forward feels like moving right → left
    // and back feels like moving left → right.
    @State private var slideForward = true

    private var currentStep: OnboardingStep { stepStack.last ?? .situation }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            topBar

            // The `id:` modifier is the key to making transitions work here.
            // When `currentStep` changes, SwiftUI sees a *different* view
            // (because its ID changed) and runs the insert/remove transition.
            // Without `id:`, SwiftUI would diff and update the same view in
            // place — no animation would play.
            Group {
                switch currentStep {
                case .situation:
                    questionView(
                        question: "What best describes your situation?",
                        subtitle: "We'll find the right Saskatchewan licence path for you.",
                        options: situationOptions
                    )
                case .age:
                    questionView(
                        question: "How old are you?",
                        subtitle: "Age determines which program you can enter.",
                        options: ageOptions
                    )
                case .vehicleType:
                    questionView(
                        question: "What do you want to drive?",
                        subtitle: "Different vehicles require different licence classes.",
                        options: vehicleOptions
                    )
                case .canadianValid:
                    questionView(
                        question: "Is your current licence valid?",
                        subtitle: "This affects whether you can transfer directly.",
                        options: canadianValidOptions
                    )
                case .intlOrigin:
                    questionView(
                        question: "Where is your licence from?",
                        subtitle: "Saskatchewan has reciprocal agreements with many countries.",
                        options: intlOriginOptions
                    )
                case .drivingExperience:
                    questionView(
                        question: "How many years have you been driving?",
                        subtitle: "Your experience level affects your licensing options.",
                        options: drivingExperienceOptions
                    )
                case .skResidency:
                    questionView(
                        question: "How long have you lived in Saskatchewan?",
                        subtitle: "New residents have a 90-day window to transfer.",
                        options: residencyOptions
                    )
                case .upgradeType:
                    questionView(
                        question: "What would you like to add?",
                        subtitle: "Choose the class you want to work toward.",
                        options: upgradeOptions
                    )
                case .result:
                    resultView
                }
            }
            .id(currentStep)
            .transition(.asymmetric(
                insertion: .move(edge: slideForward ? .trailing : .leading),
                removal:   .move(edge: slideForward ? .leading  : .trailing)
            ))
            .animation(.spring(duration: 0.35), value: currentStep)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }

    // MARK: - Top bar (progress + back)

    private var topBar: some View {
        HStack {
            if stepStack.count > 1 {
                Button {
                    goBack()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                }
            }

            Spacer()

            HStack(spacing: 5) {
                ForEach(0..<totalSteps, id: \.self) { i in
                    Circle()
                        .fill(i < stepStack.count ? Color.accentColor : Color(.systemGray4))
                        .frame(width: 7, height: 7)
                        .animation(.spring(duration: 0.3), value: stepStack.count)
                }
            }

            Spacer()

            Button("Skip") {
                hasCompletedOnboarding = true
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 14)
    }

    private var totalSteps: Int { 5 }

    // MARK: - Question screen builder

    @ViewBuilder
    private func questionView(
        question: String,
        subtitle: String,
        options: [OptionItem]
    ) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(question)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                VStack(spacing: 12) {
                    ForEach(options) { option in
                        optionCard(option)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.bottom, 32)
        }
    }

    // MARK: - Option card

    private func optionCard(_ option: OptionItem) -> some View {
        Button {
            handleAnswer(option.value)
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.accentColor.opacity(0.1))
                        .frame(width: 52, height: 52)
                    Image(systemName: option.icon)
                        .font(.title3)
                        .foregroundStyle(Color.accentColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(option.label)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    if let detail = option.detail {
                        Text(detail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Result screen

    @ViewBuilder
    private var resultView: some View {
        let rec = recommendation

        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(rec.accentColor.opacity(0.12))
                            .frame(width: 90, height: 90)
                        Image(systemName: rec.icon)
                            .font(.system(size: 38))
                            .foregroundStyle(rec.accentColor)
                    }

                    VStack(spacing: 6) {
                        Text(rec.headline)
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)

                        Text(rec.licenseClass)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(rec.accentColor)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 5)
                            .background(rec.accentColor.opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
                .padding(.top, 8)

                Text(rec.summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                if let timeline = rec.timeline {
                    HStack(spacing: 8) {
                        Image(systemName: "clock.fill")
                            .foregroundStyle(rec.accentColor)
                        Text(timeline)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(rec.accentColor.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                infoCard(
                    title: "Your next steps",
                    icon: "list.number",
                    color: rec.accentColor,
                    items: rec.steps
                )

                if !rec.restrictions.isEmpty {
                    infoCard(
                        title: "Key restrictions",
                        icon: "exclamationmark.triangle.fill",
                        color: .orange,
                        items: rec.restrictions
                    )
                }

                Button {
                    hasCompletedOnboarding = true
                } label: {
                    Text("Start Studying")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(rec.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
            .padding()
        }
    }

    private func infoCard(title: String, icon: String, color: Color, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(color)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(items.enumerated()), id: \.offset) { i, item in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(i + 1)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(color)
                            .frame(width: 18, height: 18)
                            .background(color.opacity(0.12))
                            .clipShape(Circle())
                        Text(item)
                            .font(.subheadline)
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    // MARK: - Navigation

    private func handleAnswer(_ value: String) {
        answers[currentStep.key] = value
        slideForward = true
        let next = nextStep(from: currentStep, answer: value, answers: answers)
        withAnimation {
            stepStack.append(next)
        }
    }

    private func goBack() {
        guard stepStack.count > 1 else { return }
        slideForward = false
        withAnimation {
            _ = stepStack.removeLast()
        }
    }

    // MARK: - Recommendation
    //
    // Pure computed property — derives a result from `answers` with no mutation.
    // Same input always produces the same output, making this easy to reason
    // about and straightforward to unit test later.
    private var recommendation: LicenseRecommendation {
        let situation  = answers["situation"] ?? ""
        let age        = answers["age"] ?? ""
        let vehicle    = answers["vehicleType"] ?? ""
        let canValid   = answers["canadianValid"] ?? ""
        let intlOrigin = answers["intlOrigin"] ?? ""
        let experience = answers["drivingExperience"] ?? ""
        let residency  = answers["skResidency"] ?? ""
        let upgrade    = answers["upgradeType"] ?? ""

        let isExperienced = experience == "5to10" || experience == "over10"

        switch situation {

        // ── First-time driver ──────────────────────────────────────────────
        case "new":
            if age == "under16" {
                return LicenseRecommendation(
                    headline: "Not quite yet",
                    licenseClass: "Come back at 16",
                    icon: "calendar.badge.clock",
                    accentColor: .orange,
                    summary: "Saskatchewan requires drivers to be at least 16 years old to enter the GDL program. If you're enrolled in a high school driver education course, you can start at 15.",
                    steps: [
                        "Enrol in a high school driver education program (optional, but lets you start at 15)",
                        "Study the SGI Driver's Handbook using this app",
                        "Visit an SGI motor licence issuer when you turn 16 to take the knowledge test"
                    ],
                    restrictions: [],
                    timeline: "Use the wait to study — most people who study pass first try"
                )
            }

            switch vehicle {
            case "car":
                return LicenseRecommendation(
                    headline: "You're eligible for the GDL Program",
                    licenseClass: "Class 7 Learner → Class 5 Full",
                    icon: "car.fill",
                    accentColor: .blue,
                    summary: "Saskatchewan's Graduated Driver Licensing program has three stages. You'll earn more freedom at each stage as you build experience behind the wheel.",
                    steps: [
                        "Pass the basic knowledge test and signs test at an SGI motor licence issuer",
                        "Hold your Class 7 Learner licence for at least 9 months",
                        "Pass the Class 5 road test to become a Novice 1 driver",
                        "Drive incident-free for 6 months as Novice 1",
                        "Drive incident-free for 12 months as Novice 2 to earn your full Class 5"
                    ],
                    restrictions: [
                        "Class 7: A fully licensed driver must sit in the front passenger seat at all times",
                        "All GDL stages: Zero blood alcohol and drug content",
                        "No hand-held or hands-free phone use throughout GDL",
                        "Midnight–5 am: passengers restricted to immediate family (Class 7 & Novice 1)"
                    ],
                    timeline: "Minimum 27 months from learner to full Class 5"
                )

            case "motorcycle":
                return LicenseRecommendation(
                    headline: "GDL First, Then Motorcycle",
                    licenseClass: "Class 5 → Class 6 Endorsement",
                    icon: "figure.outdoor.cycle",
                    accentColor: .purple,
                    summary: "You must hold a valid Class 5 licence before adding a motorcycle endorsement. Complete the GDL program first, then come back for your Class 6.",
                    steps: [
                        "Complete the full GDL program to earn your Class 5 (minimum 27 months)",
                        "Pass the motorcycle knowledge test",
                        "Complete an SGI-approved motorcycle training course or pass the basic ability road test",
                        "Hold your Class 6 Learner endorsement for 24 months",
                        "Pass the motorcycle road test for full Class 6"
                    ],
                    restrictions: [
                        "Cannot ride a motorcycle until Class 5 is obtained",
                        "Class 6 Learner: no passengers allowed",
                        "Parental consent required if under 18 when getting Class 6 endorsement"
                    ],
                    timeline: "27+ months for Class 5, then 24 months for Class 6"
                )

            default: // commercial
                let isOldEnough = age == "18+"
                return LicenseRecommendation(
                    headline: isOldEnough ? "GDL First, Then Commercial" : "GDL First — Then Come Back at 18",
                    licenseClass: "Class 5 → Class 1–4",
                    icon: "truck.box.fill",
                    accentColor: .indigo,
                    summary: isOldEnough
                        ? "Commercial classes (1–4) require a full Class 5 licence. Complete the GDL program first, then choose the commercial class that matches the vehicle you want to drive."
                        : "Commercial classes require you to be at least 18 years old AND hold a full Class 5. Start the GDL program now and you'll be ready when you turn 18.",
                    steps: [
                        "Complete the GDL program to earn your full Class 5 (minimum 27 months)",
                        "Choose your class: Class 4 (taxis/buses ≤24 passengers), Class 3 (multi-axle trucks), Class 2 (large buses), Class 1 (semi-trailers)",
                        "Class 1 requires mandatory entry-level training (121.5 hours)",
                        "Pass the knowledge test and road test for your chosen class"
                    ],
                    restrictions: [
                        "Must be at least 18 years old for all commercial classes",
                        "Must hold a full Class 5 (not GDL novice) before applying for commercial classes",
                        "Class 1 entry-level training is mandatory — no exemptions"
                    ],
                    timeline: "27+ months to Class 5, then commercial training varies by class"
                )
            }

        // ── Canadian province transfer ─────────────────────────────────────
        case "canadian":
            if canValid == "valid" {
                return LicenseRecommendation(
                    headline: "You Can Transfer Your Licence",
                    licenseClass: "Direct Transfer — Class 5",
                    icon: "arrow.right.circle.fill",
                    accentColor: .green,
                    summary: "Canadian provinces have inter-provincial reciprocity. If your licence is valid, SGI will generally waive the road test and credit your existing driving history.",
                    steps: [
                        "Transfer within 90 days of becoming a Saskatchewan resident",
                        "Visit an SGI motor licence issuer with your current licence, proof of identity, and proof of SK residency",
                        "A vision test is required",
                        "A knowledge test may be required depending on your home province",
                        "Obtain your Saskatchewan licence — your driving record transfers with you"
                    ],
                    restrictions: [
                        "Must transfer within 90 days of establishing residency",
                        "Your driving record (demerits, suspensions) will follow you"
                    ],
                    timeline: "Can be done in a single visit to an SGI issuer"
                )
            } else {
                return LicenseRecommendation(
                    headline: "Expired Licence — Testing Required",
                    licenseClass: "Knowledge Test + Road Test",
                    icon: "exclamationmark.circle.fill",
                    accentColor: .orange,
                    summary: "Because your licence is expired, you may not be eligible for a direct transfer. SGI may require you to pass a knowledge test and road test.",
                    steps: [
                        "Visit an SGI motor licence issuer to confirm what tests are required",
                        "Study the SGI Driver's Handbook and pass the knowledge test",
                        "Pass the Class 5 road test",
                        "Obtain your Saskatchewan Class 5 licence"
                    ],
                    restrictions: [
                        "An expired licence may not qualify for the inter-provincial road test waiver",
                        "Contact SGI directly to confirm your specific requirements"
                    ],
                    timeline: "Varies — contact SGI for a precise assessment"
                )
            }

        // ── International transfer ─────────────────────────────────────────
        case "international":
            if intlOrigin == "other" {
                // Non-reciprocal country — experience changes the messaging
                if isExperienced {
                    return LicenseRecommendation(
                        headline: "Speak to SGI First",
                        licenseClass: "Experienced Driver Assessment",
                        icon: "person.badge.clock.fill",
                        accentColor: .teal,
                        summary: "Saskatchewan's standard requirement for non-reciprocal countries is the GDL program. However, with \(experienceLabel(experience)) of driving experience, it's worth speaking with an SGI motor licence issuer before assuming you need to start from scratch — bring your full driving record from your home country.",
                        steps: [
                            "Contact or visit an SGI motor licence issuer to discuss your specific situation before starting",
                            "Bring your current foreign licence and a certified driving record (abstract) from your home country",
                            "If GDL is required: pass the knowledge test and signs test to get your Class 7 Learner",
                            "Your experience will help you progress through the stages — many experienced drivers pass road tests on their first attempt",
                            "Hold Class 7 for 9 months minimum, then pass the Class 5 road test"
                        ],
                        restrictions: [
                            "Saskatchewan does not have a formal 'experienced driver' bypass for non-reciprocal countries",
                            "GDL restrictions apply even if you have many years of experience abroad",
                            "Zero blood alcohol and drug content required throughout GDL"
                        ],
                        timeline: "Minimum 27 months if full GDL is required — visit SGI first"
                    )
                } else {
                    return LicenseRecommendation(
                        headline: "GDL Program Required",
                        licenseClass: "Class 7 Learner → Class 5 Full",
                        icon: "globe.americas.fill",
                        accentColor: .blue,
                        summary: "Saskatchewan does not have a reciprocal licence exchange agreement with your home country. You will need to enter the GDL program and earn your licence from scratch.",
                        steps: [
                            "Pass the knowledge test and signs test at an SGI motor licence issuer",
                            "Hold your Class 7 Learner licence for at least 9 months",
                            "Pass the Class 5 road test (Novice 1)",
                            "Drive incident-free for 6 months (Novice 1), then 12 months (Novice 2) for full Class 5"
                        ],
                        restrictions: [
                            "Your foreign driving experience does not exempt you from GDL stages",
                            "Zero blood alcohol and drug content throughout GDL",
                            "Supervising driver required at all times during Class 7 stage"
                        ],
                        timeline: "Minimum 27 months from learner to full Class 5"
                    )
                }
            }

            // Reciprocal country — check residency window
            if residency == "under90" {
                return LicenseRecommendation(
                    headline: "You're in the 90-Day Grace Period",
                    licenseClass: "Transfer When Ready",
                    icon: "clock.badge.checkmark.fill",
                    accentColor: .teal,
                    summary: "As a new Saskatchewan resident, you may drive on your foreign licence for up to 90 days. Use this time to gather your documents and prepare for the transfer.",
                    steps: [
                        "Continue driving on your current foreign licence for up to 90 days from the date you established residency",
                        "Gather required documents: current licence, proof of identity, proof of SK residency, and a recent driver's abstract from your home country",
                        "Visit an SGI motor licence issuer before the 90 days expire",
                        "Pass a vision test (knowledge test may also be required)",
                        "Receive your Saskatchewan Class 5 licence"
                    ],
                    restrictions: [
                        "Must transfer before the 90-day window expires",
                        "Your foreign licence must remain valid during the grace period"
                    ],
                    timeline: "Transfer before your 90-day window closes"
                )
            } else {
                return LicenseRecommendation(
                    headline: "Time to Transfer Now",
                    licenseClass: "Reciprocal Licence Exchange",
                    icon: "arrow.left.arrow.right.circle.fill",
                    accentColor: .green,
                    summary: "Your home country has a reciprocal agreement with Saskatchewan. You can exchange your licence without a road test — but your 90-day grace period has passed, so you need to act immediately.",
                    steps: [
                        "Visit an SGI motor licence issuer as soon as possible",
                        "Bring your current foreign licence, proof of identity, SK residency proof, and a recent driver's abstract",
                        "Pass a vision test",
                        "Expired foreign licence? SGI may accept licences expired within the last 5 years for reciprocal exchanges",
                        "Receive your Saskatchewan Class 5 licence"
                    ],
                    restrictions: [
                        "You may be driving without a valid licence — visit SGI immediately",
                        "Driving without a valid licence carries significant fines in Saskatchewan"
                    ],
                    timeline: "Visit SGI as soon as possible"
                )
            }

        // ── Upgrade existing SK licence ────────────────────────────────────
        case "upgrade":
            if upgrade == "motorcycle" {
                return LicenseRecommendation(
                    headline: "Adding a Motorcycle Endorsement",
                    licenseClass: "Class 6 Learner Endorsement",
                    icon: "figure.outdoor.cycle",
                    accentColor: .purple,
                    summary: "To add a motorcycle endorsement you need a valid, fully graduated Class 5. If you're past the GDL novice stages, you can start the Class 6 process now.",
                    steps: [
                        "Confirm your Class 5 is fully graduated (not a GDL novice stage)",
                        "Pass the motorcycle knowledge test and signs test",
                        "Complete an SGI-approved motorcycle training course, or pass the basic ability road test",
                        "Hold your Class 6 Learner endorsement for 24 months",
                        "Pass the motorcycle road test for full Class 6"
                    ],
                    restrictions: [
                        "Class 6 Learner: no passengers allowed",
                        "Zero blood alcohol and drug content while on learner endorsement",
                        "Parental consent required if under 18"
                    ],
                    timeline: "24 months on learner endorsement before road test"
                )
            } else {
                return LicenseRecommendation(
                    headline: "Upgrading to a Commercial Class",
                    licenseClass: "Class 1 / 2 / 3 / 4",
                    icon: "truck.box.fill",
                    accentColor: .indigo,
                    summary: "Commercial classes let you drive larger vehicles professionally. You must be 18+, hold a full (non-GDL) Class 5, and pass class-specific knowledge and road tests.",
                    steps: [
                        "Confirm you hold a full Class 5 and are at least 18",
                        "Choose your class: Class 4 (small buses/taxis), Class 3 (multi-axle trucks), Class 2 (large buses), Class 1 (semi-trailers)",
                        "Class 1 requires mandatory entry-level training: 47 hours classroom, 17.5 hours yard, 57 hours on-road",
                        "Pass the knowledge test for your chosen class",
                        "Pass the road test for your chosen class"
                    ],
                    restrictions: [
                        "Must be 18 or older — no exceptions",
                        "Must hold a full Class 5 (GDL novice stages do not qualify)",
                        "Class 1 mandatory entry-level training is required by law"
                    ],
                    timeline: "Class 4: weeks. Class 1: 121.5 hours of mandatory training minimum"
                )
            }

        default:
            return LicenseRecommendation(
                headline: "Visit an SGI Motor Licence Issuer",
                licenseClass: "SGI Assessment Required",
                icon: "questionmark.circle.fill",
                accentColor: .gray,
                summary: "Your situation may have details that need to be assessed in person. Visit your nearest SGI motor licence issuer for personalised guidance.",
                steps: ["Visit an SGI motor licence issuer with your current licence and proof of identity"],
                restrictions: [],
                timeline: nil
            )
        }
    }

    // Converts the experience answer key into a readable string for use in result summaries
    private func experienceLabel(_ value: String) -> String {
        switch value {
        case "under2":  return "under 2 years"
        case "2to5":    return "2–5 years"
        case "5to10":   return "5–10 years"
        case "over10":  return "over 10 years"
        default:        return "several years"
        }
    }

    // MARK: - Question option data

    private var situationOptions: [OptionItem] { [
        OptionItem("I've never had a driver's licence",       icon: "sparkles",                  detail: "First time going through the licensing process",           value: "new"),
        OptionItem("Moving from another Canadian province",   icon: "flag.fill",                  detail: "I have a valid or recently expired provincial licence",     value: "canadian"),
        OptionItem("Moving from another country",             icon: "globe.americas.fill",         detail: "I hold a foreign driver's licence",                        value: "international"),
        OptionItem("Upgrading my Saskatchewan licence",       icon: "arrow.up.circle.fill",        detail: "Adding motorcycle or commercial class",                    value: "upgrade"),
    ] }

    private var ageOptions: [OptionItem] { [
        OptionItem("Under 16",    icon: "figure.child",          detail: "Not yet eligible for the standard GDL program",  value: "under16"),
        OptionItem("16 or 17",    icon: "person.fill",           detail: "Old enough to enter the GDL program",            value: "16-17"),
        OptionItem("18 or older", icon: "person.fill.checkmark", detail: "Eligible for all licence classes after GDL",     value: "18+"),
    ] }

    private var vehicleOptions: [OptionItem] { [
        OptionItem("Car or light truck",         icon: "car.fill",        detail: "The standard path — Class 5",                      value: "car"),
        OptionItem("Motorcycle",                 icon: "figure.outdoor.cycle", detail: "Class 6 endorsement added to Class 5",        value: "motorcycle"),
        OptionItem("Commercial vehicle or bus",  icon: "truck.box.fill",  detail: "Class 1, 2, 3, or 4 — requires Class 5 first",     value: "commercial"),
    ] }

    private var canadianValidOptions: [OptionItem] { [
        OptionItem("Yes, it's valid",  icon: "checkmark.seal.fill",  detail: "Road test may be waived",                  value: "valid"),
        OptionItem("No, it's expired", icon: "clock.badge.xmark",    detail: "Additional testing may be required",       value: "expired"),
    ] }

    private var intlOriginOptions: [OptionItem] { [
        OptionItem("United States",                        icon: "building.columns.fill", detail: "Direct exchange available",                        value: "reciprocal"),
        OptionItem("UK, EU, Australia, Japan, or similar", icon: "globe",                 detail: "Countries with SGI reciprocal agreements",          value: "reciprocal"),
        OptionItem("Another country",                      icon: "questionmark.circle",   detail: "No reciprocal agreement with Saskatchewan",         value: "other"),
    ] }

    private var drivingExperienceOptions: [OptionItem] { [
        OptionItem("Less than 2 years", icon: "car.rear.road.lane",     detail: "Just getting started",                     value: "under2"),
        OptionItem("2–5 years",         icon: "car.fill",               detail: "Some solid experience behind the wheel",   value: "2to5"),
        OptionItem("5–10 years",        icon: "car.fill",               detail: "Experienced driver",                       value: "5to10"),
        OptionItem("More than 10 years",icon: "trophy.fill",            detail: "Veteran driver",                           value: "over10"),
    ] }

    private var residencyOptions: [OptionItem] { [
        OptionItem("Less than 90 days",  icon: "calendar",                       detail: "Still within the grace period",         value: "under90"),
        OptionItem("More than 90 days",  icon: "calendar.badge.exclamationmark", detail: "Grace period may have expired",         value: "over90"),
    ] }

    private var upgradeOptions: [OptionItem] { [
        OptionItem("Motorcycle (Class 6)",          icon: "figure.outdoor.cycle", detail: "Add a motorcycle endorsement to your Class 5",       value: "motorcycle"),
        OptionItem("Commercial vehicle (Class 1–4)",icon: "truck.box.fill",       detail: "Trucks, buses, taxis — must be 18+",                  value: "commercial"),
    ] }
}

// MARK: - Step answer key

private extension OnboardingStep {
    var key: String { String(describing: self) }
}

// MARK: - OptionItem model
//
// A small value type that carries everything one answer card needs.
// Note there is no `next` property — routing is handled centrally by
// the `nextStep(from:answer:answers:)` function, which can factor in
// *multiple* prior answers when deciding where to go. This is cleaner
// than each option carrying its own hardcoded destination.
struct OptionItem: Identifiable {
    let id = UUID()
    let label: String
    let icon: String
    let detail: String?
    let value: String

    init(_ label: String, icon: String, detail: String? = nil, value: String) {
        self.label  = label
        self.icon   = icon
        self.detail = detail
        self.value  = value
    }
}

// MARK: - Preview

#Preview {
    OnboardingView()
}
