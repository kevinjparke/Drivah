//
//  OnboardingModels.swift
//  Drivah
//

import SwiftUI

// MARK: - Step enum

enum OnboardingStep: Hashable {
    case situation
    case age
    case vehicleType
    case canadianValid
    case countryPicker
    case drivingExperience
    case skResidency
    case skResidencyDuration
    case upgradeType
    case result
}

extension OnboardingStep {
    // Used as the dictionary key when storing answers.
    var key: String { String(describing: self) }
}

// MARK: - Routing
//
// All branching lives in one pure function so the entire decision tree is
// readable in one place. Adding a new question = one new `case` here.
func nextStep(from step: OnboardingStep, answer: String, answers: [String: String]) -> OnboardingStep {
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
        return .skResidency
    case .skResidency:
        return answer == "no" ? .result : .skResidencyDuration
    case .skResidencyDuration:
        return .result
    case .upgradeType:
        return .result
    case .result:
        return .result
    }
}

// MARK: - LicenseRecommendation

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

// MARK: - OptionItem
//
// One answer card. Note there is no `next` property — routing is handled
// centrally by `nextStep()`, which can factor in multiple prior answers.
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
        Country("Grenada",                reciprocal: false),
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
