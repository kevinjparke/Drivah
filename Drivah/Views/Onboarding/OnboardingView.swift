//
//  OnboardingView.swift
//  Drivah
//
//  This file owns the view structure only — state, body, subviews, and
//  option data. Two companion files handle the rest:
//
//    OnboardingModels.swift              — types, routing, country list
//    OnboardingView+Recommendation.swift — recommendation logic (extension)

import SwiftUI

struct OnboardingView: View {

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    // Navigation stack — last item is the visible screen.
    // Tapping an answer appends; Back pops. Same concept as a browser history stack.
    @State private var stepStack: [OnboardingStep] = [.situation]
    @State private var answers: [String: String] = [:]
    @State private var slideForward = true
    @State private var countrySearch = ""

    var currentStep: OnboardingStep { stepStack.last ?? .situation }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            topBar

            // Assigning a unique `id` per step forces SwiftUI to treat each
            // screen as a brand-new view, which triggers the slide transition.
            // Without it, SwiftUI diffs the old and new content in place and
            // plays no animation at all.
            Group {
                switch currentStep {
                case .situation:
                    questionView("What best describes your situation?",
                                 subtitle: "We'll find the right Saskatchewan licence path for you.",
                                 options: situationOptions)
                case .age:
                    questionView("How old are you?",
                                 subtitle: "Age determines which program you can enter.",
                                 options: ageOptions)
                case .vehicleType:
                    questionView("What do you want to drive?",
                                 subtitle: "Different vehicles require different licence classes.",
                                 options: vehicleOptions)
                case .canadianValid:
                    questionView("Is your current licence valid?",
                                 subtitle: "This affects whether you can transfer directly.",
                                 options: canadianValidOptions)
                case .countryPicker:
                    countryPickerView
                case .drivingExperience:
                    questionView("How many years have you been driving?",
                                 subtitle: "Your experience level affects your licensing options.",
                                 options: drivingExperienceOptions)
                case .skResidency:
                    questionView("Are you already a Saskatchewan resident?",
                                 subtitle: "This determines which rules and timelines apply to you.",
                                 options: skResidencyOptions)
                case .skResidencyDuration:
                    questionView("How long have you been a Saskatchewan resident?",
                                 subtitle: "New residents have a 90-day window to transfer their licence.",
                                 options: skResidencyDurationOptions)
                case .upgradeType:
                    questionView("What would you like to add?",
                                 subtitle: "Choose the class you want to work toward.",
                                 options: upgradeOptions)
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
    private func questionView(_ question: String, subtitle: String, options: [OptionItem]) -> some View {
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
                    ForEach(options) { optionCard($0) }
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
                TextField("Search countries…", text: $countrySearch).autocorrectionDisabled()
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
        handleAnswer(country.isReciprocal ? "reciprocal" : "other")
    }

    // MARK: - Result screen

    @ViewBuilder
    var resultView: some View {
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

    func handleAnswer(_ value: String) {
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

    // MARK: - Option data

    var situationOptions: [OptionItem] { [
        OptionItem("I've never had a driver's licence",     icon: "sparkles",            detail: "First time going through the licensing process",       value: "new"),
        OptionItem("Moving from another Canadian province", icon: "flag.fill",            detail: "I have a valid or recently expired provincial licence", value: "canadian"),
        OptionItem("I have a foreign driver's licence",     icon: "globe.americas.fill",  detail: "Licence from outside Canada",                          value: "international"),
        OptionItem("Upgrading my Saskatchewan licence",     icon: "arrow.up.circle.fill", detail: "Adding motorcycle or commercial class",                value: "upgrade"),
    ] }

    var ageOptions: [OptionItem] { [
        OptionItem("Under 16",    icon: "figure.child",          detail: "Not yet eligible for the standard GDL program", value: "under16"),
        OptionItem("16 or 17",    icon: "person.fill",           detail: "Old enough to enter the GDL program",           value: "16-17"),
        OptionItem("18 or older", icon: "person.fill.checkmark", detail: "Eligible for all licence classes after GDL",    value: "18+"),
    ] }

    var vehicleOptions: [OptionItem] { [
        OptionItem("Car or light truck",        icon: "car.fill",             detail: "The standard path — Class 5",                  value: "car"),
        OptionItem("Motorcycle",                icon: "figure.outdoor.cycle", detail: "Class 6 endorsement added to Class 5",         value: "motorcycle"),
        OptionItem("Commercial vehicle or bus", icon: "truck.box.fill",       detail: "Class 1, 2, 3, or 4 — requires Class 5 first", value: "commercial"),
    ] }

    var canadianValidOptions: [OptionItem] { [
        OptionItem("Yes, it's valid",  icon: "checkmark.seal.fill", detail: "Road test may be waived",            value: "valid"),
        OptionItem("No, it's expired", icon: "clock.badge.xmark",   detail: "Additional testing may be required", value: "expired"),
    ] }

    var drivingExperienceOptions: [OptionItem] { [
        OptionItem("Less than 2 years", icon: "car.rear.road.lane", detail: "Just getting started",                   value: "under2"),
        OptionItem("2–5 years",         icon: "car.fill",           detail: "Some solid experience behind the wheel", value: "2to5"),
        OptionItem("5–10 years",        icon: "car.fill",           detail: "Experienced driver",                     value: "5to10"),
        OptionItem("More than 10 years",icon: "trophy.fill",        detail: "Veteran driver",                         value: "over10"),
    ] }

    var skResidencyOptions: [OptionItem] { [
        OptionItem("Yes, I live in Saskatchewan", icon: "house.fill",       detail: "I have established residency here",    value: "yes"),
        OptionItem("No, not yet",                 icon: "airplane.arrival", detail: "Planning to move or just researching", value: "no"),
    ] }

    var skResidencyDurationOptions: [OptionItem] { [
        OptionItem("Less than 90 days", icon: "calendar",                       detail: "Still within the grace period", value: "under90"),
        OptionItem("More than 90 days", icon: "calendar.badge.exclamationmark", detail: "Grace period may have expired", value: "over90"),
    ] }

    var upgradeOptions: [OptionItem] { [
        OptionItem("Motorcycle (Class 6)",           icon: "figure.outdoor.cycle", detail: "Add a motorcycle endorsement to your Class 5", value: "motorcycle"),
        OptionItem("Commercial vehicle (Class 1–4)", icon: "truck.box.fill",       detail: "Trucks, buses, taxis — must be 18+",            value: "commercial"),
    ] }
}

// MARK: - Preview

#Preview {
    OnboardingView()
}
