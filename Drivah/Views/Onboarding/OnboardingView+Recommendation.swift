//
//  OnboardingView+Recommendation.swift
//  Drivah
//
//  Swift extensions let you add methods and computed properties to a type
//  across multiple files. The compiler merges them — it's the same struct.
//  Think of it like splitting a JavaScript class across files using mixins,
//  except it's a first-class language feature with no runtime overhead.

import SwiftUI

extension OnboardingView {

    // MARK: - Recommendation
    //
    // Pure computed property — derives a result from `answers` with no mutation.
    // Same input always produces the same output, which makes this straightforward
    // to unit test and easy to reason about when adding new paths.
    var recommendation: LicenseRecommendation {
        let situation  = answers["situation"] ?? ""
        let age        = answers["age"] ?? ""
        let vehicle    = answers["vehicleType"] ?? ""
        let canValid   = answers["canadianValid"] ?? ""
        let intlOrigin = answers["countryPicker"] ?? ""   // "reciprocal" or "other"
        let country    = answers["countryName"] ?? "your home country"
        let experience = answers["drivingExperience"] ?? ""
        let isResident = answers["skResidency"] ?? ""
        let duration   = answers["skResidencyDuration"] ?? ""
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
                    summary: "Saskatchewan requires drivers to be at least 16. If you're enrolled in a high school driver education program you can start at 15.",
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
                    summary: "Saskatchewan's Graduated Driver Licensing program has three stages. You earn more independence at each stage as you gain experience.",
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
                        "Complete an SGI-approved motorcycle training course or the basic ability road test",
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
                        "Choose: Class 4 (buses ≤24/taxis), Class 3 (multi-axle trucks), Class 2 (large buses), Class 1 (semi-trailers)",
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
                    summary: "Canadian provinces have inter-provincial reciprocity. SGI will generally waive the road test and credit your existing driving history.",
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
            if isResident == "no" {
                // Not yet a resident — planning to move or just researching
                if intlOrigin == "other" {
                    return LicenseRecommendation(
                        headline: "You'll Need the GDL Program",
                        licenseClass: "Class 7 Learner → Class 5 Full",
                        icon: "globe.americas.fill",
                        accentColor: .blue,
                        summary: "Saskatchewan doesn't have a reciprocal agreement with \(country). Once you establish residency, you'll need to complete the GDL program.",
                        steps: [
                            "Once you move to Saskatchewan, visit an SGI motor licence issuer",
                            "Pass the knowledge and signs tests to get your Class 7 Learner",
                            "Hold Class 7 for at least 9 months",
                            "Pass the Class 5 road test (Novice 1)",
                            "Drive incident-free for 6 months (Novice 1) then 12 months (Novice 2) for full Class 5"
                        ],
                        restrictions: [
                            "Foreign experience does not exempt you from GDL stages",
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
                            "Once you establish SK residency, your 90-day window begins",
                            "Visit an SGI motor licence issuer within 90 days",
                            "Bring your \(country) licence, proof of identity, SK residency proof, and a driver's abstract",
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
                return isExperienced
                    ? LicenseRecommendation(
                        headline: "Speak to SGI First",
                        licenseClass: "Experienced Driver Assessment",
                        icon: "person.badge.clock.fill",
                        accentColor: .teal,
                        summary: "Saskatchewan's standard requirement for drivers from \(country) is the full GDL program. With \(experienceLabel(experience)) of experience however, speak with SGI directly before assuming you need to start from scratch — bring your full driving record.",
                        steps: [
                            "Visit an SGI motor licence issuer to discuss your situation first",
                            "Bring your \(country) licence and a certified driving abstract",
                            "If GDL is required: pass the knowledge and signs tests for your Class 7 Learner",
                            "Your experience will help — many experienced drivers pass road tests first attempt",
                            "Hold Class 7 for 9 months minimum, then pass the Class 5 road test"
                        ],
                        restrictions: [
                            "No formal experienced-driver bypass for non-reciprocal countries",
                            "GDL restrictions apply even with years of foreign experience",
                            "Zero blood alcohol and drug content throughout GDL"
                        ],
                        timeline: "Minimum 27 months if full GDL required — visit SGI first"
                      )
                    : LicenseRecommendation(
                        headline: "GDL Program Required",
                        licenseClass: "Class 7 Learner → Class 5 Full",
                        icon: "globe.americas.fill",
                        accentColor: .blue,
                        summary: "Saskatchewan doesn't have a reciprocal agreement with \(country). You'll need to complete the GDL program to earn your Saskatchewan licence.",
                        steps: [
                            "Pass the knowledge and signs tests at an SGI motor licence issuer",
                            "Hold your Class 7 Learner licence for at least 9 months",
                            "Pass the Class 5 road test (Novice 1)",
                            "Drive incident-free for 6 months (Novice 1) then 12 months (Novice 2) for full Class 5"
                        ],
                        restrictions: [
                            "Foreign experience does not exempt you from GDL stages",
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
                    summary: "As a new SK resident from \(country), you can drive on your foreign licence for up to 90 days from the date you established residency.",
                    steps: [
                        "Continue driving on your \(country) licence until the 90-day window closes",
                        "Gather: current licence, proof of identity, proof of SK residency, and a driver's abstract from \(country)",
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
                        "Bring your \(country) licence, proof of identity, SK residency proof, and a driver's abstract",
                        "Pass a vision test",
                        "Note: SGI may accept licences expired within the last 5 years for reciprocal exchanges",
                        "Receive your Saskatchewan Class 5 licence"
                    ],
                    restrictions: [
                        "You may currently be driving without a valid licence",
                        "Driving without a valid licence carries significant fines in Saskatchewan"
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
                        "Complete an SGI-approved motorcycle training course or the basic ability road test",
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

    func experienceLabel(_ value: String) -> String {
        switch value {
        case "under2": return "under 2 years"
        case "2to5":   return "2–5 years"
        case "5to10":  return "5–10 years"
        case "over10": return "over 10 years"
        default:       return "several years"
        }
    }
}
