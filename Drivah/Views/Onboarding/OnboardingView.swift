//
//  OnboardingView.swift
//  Drivah
//

import SwiftUI

// MARK: - Step enum

enum OnboardingStep: Hashable {
    case situation
    case age
    case vehicleType
    case canadianValid
    case countryPicker      // full searchable country list
    case drivingExperience
    case skResidency        // are you already a SK resident?
    case skResidencyDuration // if yes: how long?
    case upgradeType
    case result
}

// MARK: - Routing
//
// All branching logic lives in one pure function.
// Keeping routing centralised means the entire decision tree is readable
// in one place, and adding a question only requires one new `case`.
private func nextStep(from step: OnboardingStep, answer: String, answers: [String: String]) -> OnboardingStep {
    switch step {
    case .situation:
        switch answer {
        case "new":           return .age
        case "canadian":      return .canadianValid
        case "international": return .countryPicker
        case "upgrade":       return .upgradeType
        default:              return .result
        }
    case .age:
        return answer == "under16" ? .result : .vehicleType
    case .vehicleType:
        return .result
    case .canadianValid:
        return .result
    case .countryPicker:
        return .drivingExperience
    case .drivingExperience:
        // Ask whether they're already a SK resident (applies to all international drivers)
        return .skResidency
    case .skResidency:
        if answer == "no" {
            // Not yet a resident — their 90-day clock hasn't started
            return .result
        }
        // Already a resident — ask how long so we know if the grace period is up
        return .skResidencyDuration
    case .skResidencyDuration:
        return .result
    case .upgradeType:
        return .result
    case .result:
        return .result
    }
}

// MARK: - Recommendation model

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

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var stepStack: [OnboardingStep] = [.situation]
    @State private var answers: [String: String] = [:]
    @State private var slideForward = true
    @State private var countrySearch = ""

    private var currentStep: OnboardingStep { stepStack.last ?? .situation }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            topBar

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
                case .countryPicker:
                    countryPickerView
                case .drivingExperience:
                    questionView(
                        question: "How many years have you been driving?",
                        subtitle: "Your experience level affects your licensing options.",
                        options: drivingExperienceOptions
                    )
                case .skResidency:
                    questionView(
                        question: "Are you already a Saskatchewan resident?",
                        subtitle: "This determines which rules and timelines apply to you.",
                        options: skResidencyOptions
                    )
                case .skResidencyDuration:
                    questionView(
                        question: "How long have you been a Saskatchewan resident?",
                        subtitle: "New residents have a 90-day window to transfer their licence.",
                        options: skResidencyDurationOptions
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

    // MARK: - Top bar

    private var topBar: some View {
        HStack {
            if stepStack.count > 1 {
                Button { goBack() } label: {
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
                ForEach(0..<6, id: \.self) { i in
                    Circle()
                        .fill(i < stepStack.count ? Color.accentColor : Color(.systemGray4))
                        .frame(width: 7, height: 7)
                        .animation(.spring(duration: 0.3), value: stepStack.count)
                }
            }

            Spacer()

            Button("Skip") { hasCompletedOnboarding = true }
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 14)
    }

    // MARK: - Generic question screen

    @ViewBuilder
    private func questionView(question: String, subtitle: String, options: [OptionItem]) -> some View {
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

    private func optionCard(_ option: OptionItem) -> some View {
        Button { handleAnswer(option.value) } label: {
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

    // MARK: - Country picker

    private var countryPickerView: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Where is your licence from?")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Select your home country. We'll check if it has a reciprocal agreement with Saskatchewan.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 12)

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search countries…", text: $countrySearch)
                    .autocorrectionDisabled()
                if !countrySearch.isEmpty {
                    Button { countrySearch = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
            }
            .padding(10)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)
            .padding(.bottom, 4)

            // List renders rows lazily — only what's on screen is created,
            // same principle as a virtualised list in React or FlatList in RN.
            List(filteredCountries) { country in
                Button { selectCountry(country) } label: {
                    HStack {
                        Text(country.name).foregroundStyle(.primary)
                        Spacer()
                        if country.isReciprocal {
                            Label("Reciprocal", systemImage: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundStyle(.green)
                        }
                    }
                }
            }
            .listStyle(.plain)
        }
    }

    private var filteredCountries: [Country] {
        countrySearch.isEmpty
            ? Country.all
            : Country.all.filter { $0.name.localizedCaseInsensitiveContains(countrySearch) }
    }

    private func selectCountry(_ country: Country) {
        answers["countryName"] = country.name
        // Store routing value separately from display name
        handleAnswer(country.isReciprocal ? "reciprocal" : "other")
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
                        Image(systemName: "clock.fill").foregroundStyle(rec.accentColor)
                        Text(timeline).font(.subheadline).fontWeight(.medium)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(rec.accentColor.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                infoCard(title: "Your next steps", icon: "list.number",
                         color: rec.accentColor, items: rec.steps)

                if !rec.restrictions.isEmpty {
                    infoCard(title: "Key restrictions", icon: "exclamationmark.triangle.fill",
                             color: .orange, items: rec.restrictions)
                }

                Button { hasCompletedOnboarding = true } label: {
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
        withAnimation { stepStack.append(next) }
    }

    private func goBack() {
        guard stepStack.count > 1 else { return }
        slideForward = false
        withAnimation { _ = stepStack.removeLast() }
    }

    // MARK: - Recommendation

    private var recommendation: LicenseRecommendation {
        let situation   = answers["situation"] ?? ""
        let age         = answers["age"] ?? ""
        let vehicle     = answers["vehicleType"] ?? ""
        let canValid    = answers["canadianValid"] ?? ""
        let intlOrigin  = answers["countryPicker"] ?? ""   // "reciprocal" or "other"
        let country     = answers["countryName"] ?? "your home country"
        let experience  = answers["drivingExperience"] ?? ""
        let isResident  = answers["skResidency"] ?? ""     // "yes" or "no"
        let duration    = answers["skResidencyDuration"] ?? "" // "under90" or "over90"
        let upgrade     = answers["upgradeType"] ?? ""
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
                    summary: "Saskatchewan requires drivers to be at least 16 years old. If you're in a high school driver education program, you can start at 15.",
                    steps: [
                        "Enrol in a high school driver education program (allows you to start at 15)",
                        "Study the SGI Driver's Handbook using this app",
                        "Visit an SGI motor licence issuer when you turn 16 to take the knowledge test"
                    ],
                    restrictions: [],
                    timeline: "Use the wait to study — most people who prepare pass first try"
                )
            }
            switch vehicle {
            case "car":
                return LicenseRecommendation(
                    headline: "You're eligible for the GDL Program",
                    licenseClass: "Class 7 Learner → Class 5 Full",
                    icon: "car.fill",
                    accentColor: .blue,
                    summary: "Saskatchewan's Graduated Driver Licensing program has three stages. You earn more independence at each stage as you build experience.",
                    steps: [
                        "Pass the knowledge test and signs test at an SGI motor licence issuer",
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
                    summary: "You need a valid Class 5 before adding a motorcycle endorsement. Complete GDL first, then come back for Class 6.",
                    steps: [
                        "Complete the full GDL program to earn your Class 5 (minimum 27 months)",
                        "Pass the motorcycle knowledge test",
                        "Complete an SGI-approved motorcycle training course or pass the basic ability road test",
                        "Hold your Class 6 Learner endorsement for 24 months",
                        "Pass the motorcycle road test for full Class 6"
                    ],
                    restrictions: [
                        "Cannot ride until Class 5 is obtained",
                        "Class 6 Learner: no passengers allowed",
                        "Parental consent required if under 18"
                    ],
                    timeline: "27+ months for Class 5, then 24 months for Class 6"
                )
            default: // commercial
                return LicenseRecommendation(
                    headline: age == "18+" ? "GDL First, Then Commercial" : "GDL First — Then Come Back at 18",
                    licenseClass: "Class 5 → Class 1–4",
                    icon: "truck.box.fill",
                    accentColor: .indigo,
                    summary: age == "18+"
                        ? "Commercial classes require a full Class 5. Complete GDL first, then choose the commercial class for your vehicle."
                        : "Commercial classes require you to be 18+ AND hold a full Class 5. Start GDL now.",
                    steps: [
                        "Complete the GDL program to earn your full Class 5 (minimum 27 months)",
                        "Choose: Class 4 (buses ≤24 / taxis), Class 3 (multi-axle trucks), Class 2 (large buses), Class 1 (semi-trailers)",
                        "Class 1 requires mandatory entry-level training (121.5 hours)",
                        "Pass the knowledge and road test for your chosen class"
                    ],
                    restrictions: [
                        "Must be 18+ for all commercial classes",
                        "Must hold full Class 5 — GDL novice stages do not qualify",
                        "Class 1 entry-level training is mandatory by law"
                    ],
                    timeline: "27+ months to Class 5, then commercial training varies"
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
                    summary: "Canadian provinces have inter-provincial reciprocity. SGI will generally waive the road test and credit your driving history.",
                    steps: [
                        "Transfer within 90 days of becoming a Saskatchewan resident",
                        "Visit an SGI motor licence issuer with your licence, proof of identity, and proof of SK residency",
                        "Pass a vision test",
                        "A knowledge test may be required depending on your home province",
                        "Receive your Saskatchewan licence — your driving record transfers with you"
                    ],
                    restrictions: [
                        "Must transfer within 90 days of establishing residency",
                        "Your driving record (demerits, suspensions) follows you"
                    ],
                    timeline: "Can be done in a single visit to an SGI issuer"
                )
            } else {
                return LicenseRecommendation(
                    headline: "Expired Licence — Testing Required",
                    licenseClass: "Knowledge Test + Road Test",
                    icon: "exclamationmark.circle.fill",
                    accentColor: .orange,
                    summary: "An expired licence may not qualify for a direct transfer. SGI may require a knowledge test and road test.",
                    steps: [
                        "Visit an SGI motor licence issuer to confirm which tests are required",
                        "Study the SGI Driver's Handbook and pass the knowledge test",
                        "Pass the Class 5 road test",
                        "Receive your Saskatchewan Class 5 licence"
                    ],
                    restrictions: ["Contact SGI directly to confirm your specific requirements"],
                    timeline: "Varies — contact SGI for a precise assessment"
                )
            }

        // ── International driver ───────────────────────────────────────────
        case "international":
            // Non-resident (planning to move or just arrived)
            if isResident == "no" {
                if intlOrigin == "other" {
                    return LicenseRecommendation(
                        headline: "You'll Need to Enter the GDL Program",
                        licenseClass: "Class 7 Learner → Class 5 Full",
                        icon: "globe.americas.fill",
                        accentColor: .blue,
                        summary: "Saskatchewan does not have a reciprocal agreement with \(country). Once you establish residency, you'll need to complete the GDL program to get your Saskatchewan licence.",
                        steps: [
                            "Once you move to Saskatchewan, visit an SGI motor licence issuer",
                            "Pass the knowledge test and signs test to get your Class 7 Learner",
                            "Hold Class 7 for at least 9 months",
                            "Pass the Class 5 road test (Novice 1)",
                            "Drive incident-free for 6 months (Novice 1) then 12 months (Novice 2) for full Class 5"
                        ],
                        restrictions: [
                            "Foreign driving experience does not exempt you from GDL stages",
                            "Zero blood alcohol and drug content throughout GDL",
                            "Supervising driver required at all times during Class 7"
                        ],
                        timeline: "Minimum 27 months from learner to full Class 5"
                    )
                } else {
                    return LicenseRecommendation(
                        headline: "You Can Transfer When You Arrive",
                        licenseClass: "Reciprocal Licence Exchange",
                        icon: "airplane.arrival",
                        accentColor: .teal,
                        summary: "\(country) has a reciprocal agreement with Saskatchewan. Once you establish residency, you have 90 days to transfer your licence without a road test.",
                        steps: [
                            "Once you establish Saskatchewan residency, your 90-day transfer window begins",
                            "Visit an SGI motor licence issuer within 90 days of becoming a resident",
                            "Bring your \(country) licence, proof of identity, proof of SK residency, and a recent driver's abstract",
                            "Pass a vision test",
                            "Receive your Saskatchewan Class 5 licence"
                        ],
                        restrictions: [
                            "Transfer must happen within 90 days of establishing SK residency",
                            "Your \(country) licence must be valid at the time of transfer"
                        ],
                        timeline: "Can be done in a single visit once you're a resident"
                    )
                }
            }

            // Already a Saskatchewan resident
            if intlOrigin == "other" {
                // Non-reciprocal — experience affects the message
                return isExperienced
                    ? LicenseRecommendation(
                        headline: "Speak to SGI First",
                        licenseClass: "Experienced Driver Assessment",
                        icon: "person.badge.clock.fill",
                        accentColor: .teal,
                        summary: "Saskatchewan's standard requirement for drivers from \(country) is the full GDL program. With \(experienceLabel(experience)) of experience however, it's worth speaking with SGI directly — bring your full driving record.",
                        steps: [
                            "Visit an SGI motor licence issuer to discuss your situation before starting",
                            "Bring your \(country) licence and a certified driving abstract from \(country)",
                            "If GDL is required: pass the knowledge and signs tests for your Class 7 Learner",
                            "Your experience will help — many experienced drivers pass road tests on the first attempt",
                            "Hold Class 7 for 9 months minimum, then pass the Class 5 road test"
                        ],
                        restrictions: [
                            "No formal experienced-driver bypass exists for non-reciprocal countries",
                            "GDL restrictions apply even with years of experience abroad",
                            "Zero blood alcohol and drug content throughout GDL"
                        ],
                        timeline: "Minimum 27 months if full GDL required — visit SGI first"
                      )
                    : LicenseRecommendation(
                        headline: "GDL Program Required",
                        licenseClass: "Class 7 Learner → Class 5 Full",
                        icon: "globe.americas.fill",
                        accentColor: .blue,
                        summary: "Saskatchewan does not have a reciprocal agreement with \(country). You'll need to complete the GDL program to earn your Saskatchewan licence.",
                        steps: [
                            "Pass the knowledge test and signs test at an SGI motor licence issuer",
                            "Hold your Class 7 Learner licence for at least 9 months",
                            "Pass the Class 5 road test (Novice 1)",
                            "Drive incident-free for 6 months (Novice 1) then 12 months (Novice 2) for full Class 5"
                        ],
                        restrictions: [
                            "Foreign driving experience does not exempt you from GDL stages",
                            "Zero blood alcohol and drug content throughout GDL",
                            "Supervising driver required at all times during Class 7"
                        ],
                        timeline: "Minimum 27 months from learner to full Class 5"
                      )
            }

            // Reciprocal country + already a resident — check grace period
            if duration == "under90" {
                return LicenseRecommendation(
                    headline: "You're in the 90-Day Grace Period",
                    licenseClass: "Transfer Before It Expires",
                    icon: "clock.badge.checkmark.fill",
                    accentColor: .teal,
                    summary: "As a Saskatchewan resident from \(country), you can drive on your foreign licence for up to 90 days from the date you established residency. Use the time to get your documents ready.",
                    steps: [
                        "Continue driving on your \(country) licence until the 90-day window closes",
                        "Gather: current licence, proof of identity, proof of SK residency, and a recent driver's abstract from \(country)",
                        "Visit an SGI motor licence issuer before the 90 days expire",
                        "Pass a vision test (knowledge test may also be required)",
                        "Receive your Saskatchewan Class 5 licence"
                    ],
                    restrictions: [
                        "Must transfer before the 90-day window expires",
                        "Your \(country) licence must remain valid during the grace period"
                    ],
                    timeline: "Transfer before your 90-day window closes"
                )
            } else {
                return LicenseRecommendation(
                    headline: "Transfer Immediately",
                    licenseClass: "Reciprocal Licence Exchange",
                    icon: "exclamationmark.arrow.circlepath",
                    accentColor: .red,
                    summary: "\(country) has a reciprocal agreement with Saskatchewan, but your 90-day grace period has passed. You may be driving without a valid licence — visit SGI as soon as possible.",
                    steps: [
                        "Visit an SGI motor licence issuer immediately",
                        "Bring your \(country) licence, proof of identity, SK residency proof, and a recent driver's abstract",
                        "Pass a vision test",
                        "Note: SGI may accept licences expired within the last 5 years for reciprocal exchanges",
                        "Receive your Saskatchewan Class 5 licence"
                    ],
                    restrictions: [
                        "You may currently be driving without a valid licence in Saskatchewan",
                        "Driving without a valid licence carries significant fines"
                    ],
                    timeline: "Visit SGI immediately"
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
                    summary: "To add a motorcycle endorsement you need a fully graduated Class 5. If you're past the GDL novice stages, you can start Class 6 now.",
                    steps: [
                        "Confirm your Class 5 is fully graduated (not a GDL novice stage)",
                        "Pass the motorcycle knowledge test and signs test",
                        "Complete an SGI-approved motorcycle training course, or pass the basic ability road test",
                        "Hold your Class 6 Learner endorsement for 24 months",
                        "Pass the motorcycle road test for full Class 6"
                    ],
                    restrictions: [
                        "Class 6 Learner: no passengers allowed",
                        "Zero blood alcohol and drug content on learner endorsement",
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
                    summary: "Commercial classes require you to be 18+, hold a full (non-GDL) Class 5, and pass class-specific tests.",
                    steps: [
                        "Confirm you hold a full Class 5 and are at least 18",
                        "Choose: Class 4 (small buses/taxis), Class 3 (multi-axle trucks), Class 2 (large buses), Class 1 (semi-trailers)",
                        "Class 1 requires mandatory entry-level training: 47h classroom + 17.5h yard + 57h on-road",
                        "Pass the knowledge test and road test for your chosen class"
                    ],
                    restrictions: [
                        "Must be 18+ — no exceptions",
                        "GDL novice stages do not qualify — must be full Class 5",
                        "Class 1 mandatory training is required by law"
                    ],
                    timeline: "Class 4: weeks. Class 1: 121.5 hours mandatory training minimum"
                )
            }

        default:
            return LicenseRecommendation(
                headline: "Visit an SGI Motor Licence Issuer",
                licenseClass: "SGI Assessment Required",
                icon: "questionmark.circle.fill",
                accentColor: .gray,
                summary: "Your situation may need to be assessed in person. Visit your nearest SGI motor licence issuer for personalised guidance.",
                steps: ["Visit an SGI motor licence issuer with your current licence and proof of identity"],
                restrictions: [],
                timeline: nil
            )
        }
    }

    private func experienceLabel(_ value: String) -> String {
        switch value {
        case "under2": return "under 2 years"
        case "2to5":   return "2–5 years"
        case "5to10":  return "5–10 years"
        case "over10": return "over 10 years"
        default:       return "several years"
        }
    }

    // MARK: - Option data

    private var situationOptions: [OptionItem] { [
        OptionItem("I've never had a driver's licence",     icon: "sparkles",            detail: "First time going through the licensing process",       value: "new"),
        OptionItem("Moving from another Canadian province", icon: "flag.fill",            detail: "I have a valid or recently expired provincial licence", value: "canadian"),
        OptionItem("I have a foreign driver's licence",     icon: "globe.americas.fill",  detail: "Licence from outside Canada",                          value: "international"),
        OptionItem("Upgrading my Saskatchewan licence",     icon: "arrow.up.circle.fill", detail: "Adding motorcycle or commercial class",                value: "upgrade"),
    ] }

    private var ageOptions: [OptionItem] { [
        OptionItem("Under 16",    icon: "figure.child",          detail: "Not yet eligible for the standard GDL program", value: "under16"),
        OptionItem("16 or 17",    icon: "person.fill",           detail: "Old enough to enter the GDL program",           value: "16-17"),
        OptionItem("18 or older", icon: "person.fill.checkmark", detail: "Eligible for all licence classes after GDL",    value: "18+"),
    ] }

    private var vehicleOptions: [OptionItem] { [
        OptionItem("Car or light truck",        icon: "car.fill",             detail: "The standard path — Class 5",                  value: "car"),
        OptionItem("Motorcycle",                icon: "figure.outdoor.cycle", detail: "Class 6 endorsement added to Class 5",         value: "motorcycle"),
        OptionItem("Commercial vehicle or bus", icon: "truck.box.fill",       detail: "Class 1, 2, 3, or 4 — requires Class 5 first", value: "commercial"),
    ] }

    private var canadianValidOptions: [OptionItem] { [
        OptionItem("Yes, it's valid",  icon: "checkmark.seal.fill", detail: "Road test may be waived",            value: "valid"),
        OptionItem("No, it's expired", icon: "clock.badge.xmark",   detail: "Additional testing may be required", value: "expired"),
    ] }

    private var drivingExperienceOptions: [OptionItem] { [
        OptionItem("Less than 2 years", icon: "car.rear.road.lane", detail: "Just getting started",                   value: "under2"),
        OptionItem("2–5 years",         icon: "car.fill",           detail: "Some solid experience behind the wheel", value: "2to5"),
        OptionItem("5–10 years",        icon: "car.fill",           detail: "Experienced driver",                     value: "5to10"),
        OptionItem("More than 10 years",icon: "trophy.fill",        detail: "Veteran driver",                         value: "over10"),
    ] }

    private var skResidencyOptions: [OptionItem] { [
        OptionItem("Yes, I live in Saskatchewan", icon: "house.fill",       detail: "I have established residency here",         value: "yes"),
        OptionItem("No, not yet",                 icon: "airplane.arrival", detail: "Planning to move or just researching",      value: "no"),
    ] }

    private var skResidencyDurationOptions: [OptionItem] { [
        OptionItem("Less than 90 days", icon: "calendar",                       detail: "Still within the grace period", value: "under90"),
        OptionItem("More than 90 days", icon: "calendar.badge.exclamationmark", detail: "Grace period may have expired", value: "over90"),
    ] }

    private var upgradeOptions: [OptionItem] { [
        OptionItem("Motorcycle (Class 6)",           icon: "figure.outdoor.cycle", detail: "Add a motorcycle endorsement to your Class 5", value: "motorcycle"),
        OptionItem("Commercial vehicle (Class 1–4)", icon: "truck.box.fill",       detail: "Trucks, buses, taxis — must be 18+",            value: "commercial"),
    ] }
}

// MARK: - Step answer key

private extension OnboardingStep {
    var key: String { String(describing: self) }
}

// MARK: - OptionItem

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

// MARK: - Country

struct Country: Identifiable {
    let id = UUID()
    let name: String
    let isReciprocal: Bool

    init(_ name: String, reciprocal: Bool) {
        self.name = name
        self.isReciprocal = reciprocal
    }

    // Sorted alphabetically. isReciprocal = true means Saskatchewan has a
    // direct licence exchange agreement — no road test required on transfer.
    // Source: SGI Saskatchewan Drivers Licence Reciprocity Chart.
    static let all: [Country] = [
        Country("Afghanistan",            reciprocal: false),
        Country("Albania",                reciprocal: false),
        Country("Algeria",                reciprocal: false),
        Country("Argentina",              reciprocal: false),
        Country("Armenia",                reciprocal: false),
        Country("Australia",              reciprocal: true),
        Country("Austria",                reciprocal: true),
        Country("Azerbaijan",             reciprocal: false),
        Country("Bangladesh",             reciprocal: false),
        Country("Belarus",                reciprocal: false),
        Country("Belgium",                reciprocal: true),
        Country("Bolivia",                reciprocal: false),
        Country("Bosnia and Herzegovina", reciprocal: false),
        Country("Brazil",                 reciprocal: false),
        Country("Bulgaria",               reciprocal: true),
        Country("Cambodia",               reciprocal: false),
        Country("Chile",                  reciprocal: false),
        Country("China",                  reciprocal: false),
        Country("Colombia",               reciprocal: false),
        Country("Croatia",                reciprocal: true),
        Country("Cuba",                   reciprocal: false),
        Country("Cyprus",                 reciprocal: true),
        Country("Czech Republic",         reciprocal: true),
        Country("Denmark",                reciprocal: true),
        Country("Dominican Republic",     reciprocal: false),
        Country("Ecuador",                reciprocal: false),
        Country("Egypt",                  reciprocal: false),
        Country("El Salvador",            reciprocal: false),
        Country("Estonia",                reciprocal: true),
        Country("Ethiopia",               reciprocal: false),
        Country("Finland",                reciprocal: true),
        Country("France",                 reciprocal: true),
        Country("Georgia",                reciprocal: false),
        Country("Germany",                reciprocal: true),
        Country("Ghana",                  reciprocal: false),
        Country("Greece",                 reciprocal: true),
        Country("Guatemala",              reciprocal: false),
        Country("Haiti",                  reciprocal: false),
        Country("Honduras",               reciprocal: false),
        Country("Hungary",                reciprocal: true),
        Country("Iceland",                reciprocal: true),
        Country("India",                  reciprocal: false),
        Country("Indonesia",              reciprocal: false),
        Country("Iran",                   reciprocal: false),
        Country("Iraq",                   reciprocal: false),
        Country("Ireland",                reciprocal: true),
        Country("Isle of Man",            reciprocal: true),
        Country("Israel",                 reciprocal: false),
        Country("Italy",                  reciprocal: true),
        Country("Jamaica",                reciprocal: false),
        Country("Japan",                  reciprocal: true),
        Country("Jersey",                 reciprocal: true),
        Country("Jordan",                 reciprocal: false),
        Country("Kazakhstan",             reciprocal: false),
        Country("Kenya",                  reciprocal: false),
        Country("Kuwait",                 reciprocal: false),
        Country("Latvia",                 reciprocal: true),
        Country("Lebanon",                reciprocal: false),
        Country("Libya",                  reciprocal: false),
        Country("Liechtenstein",          reciprocal: true),
        Country("Lithuania",              reciprocal: true),
        Country("Luxembourg",             reciprocal: true),
        Country("Malaysia",               reciprocal: false),
        Country("Malta",                  reciprocal: true),
        Country("Mexico",                 reciprocal: false),
        Country("Morocco",                reciprocal: false),
        Country("Myanmar",                reciprocal: false),
        Country("Nepal",                  reciprocal: false),
        Country("Netherlands",            reciprocal: true),
        Country("New Zealand",            reciprocal: true),
        Country("Nicaragua",              reciprocal: false),
        Country("Nigeria",                reciprocal: false),
        Country("Norway",                 reciprocal: true),
        Country("Pakistan",               reciprocal: false),
        Country("Panama",                 reciprocal: false),
        Country("Paraguay",               reciprocal: false),
        Country("Peru",                   reciprocal: false),
        Country("Philippines",            reciprocal: false),
        Country("Poland",                 reciprocal: true),
        Country("Portugal",               reciprocal: true),
        Country("Qatar",                  reciprocal: false),
        Country("Romania",                reciprocal: true),
        Country("Russia",                 reciprocal: false),
        Country("Saudi Arabia",           reciprocal: false),
        Country("Senegal",                reciprocal: false),
        Country("Serbia",                 reciprocal: false),
        Country("Singapore",              reciprocal: false),
        Country("Slovakia",               reciprocal: true),
        Country("Slovenia",               reciprocal: true),
        Country("Somalia",                reciprocal: false),
        Country("South Africa",           reciprocal: false),
        Country("South Korea",            reciprocal: true),
        Country("Spain",                  reciprocal: true),
        Country("Sri Lanka",              reciprocal: false),
        Country("Sudan",                  reciprocal: false),
        Country("Sweden",                 reciprocal: true),
        Country("Switzerland",            reciprocal: true),
        Country("Syria",                  reciprocal: false),
        Country("Taiwan",                 reciprocal: true),
        Country("Tanzania",               reciprocal: false),
        Country("Thailand",               reciprocal: false),
        Country("Trinidad and Tobago",    reciprocal: false),
        Country("Tunisia",                reciprocal: false),
        Country("Turkey",                 reciprocal: false),
        Country("Uganda",                 reciprocal: false),
        Country("Ukraine",                reciprocal: true),
        Country("United Arab Emirates",   reciprocal: false),
        Country("United Kingdom",         reciprocal: true),
        Country("United States",          reciprocal: true),
        Country("Uruguay",                reciprocal: false),
        Country("Uzbekistan",             reciprocal: false),
        Country("Venezuela",              reciprocal: false),
        Country("Vietnam",                reciprocal: false),
        Country("Yemen",                  reciprocal: false),
        Country("Zimbabwe",               reciprocal: false),
    ].sorted { $0.name < $1.name }
}

// MARK: - Preview

#Preview {
    OnboardingView()
}
