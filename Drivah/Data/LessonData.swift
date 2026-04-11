//
//  LessonData.swift
//  Drivah
//

import SwiftUI

// MARK: - Model

struct Lesson: Identifiable, Hashable {
    let id: String
    let title: String
    let icon: String
    let colorHex: String
    let readMinutes: Int
    let sections: [LessonSection]

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: Lesson, rhs: Lesson) -> Bool { lhs.id == rhs.id }
}

// Body formatting rules (parsed by LessonDetailView):
//   Lines starting with "• " → bullet point
//   Lines starting with "★ " → highlighted callout (full line)
//   All other lines          → plain paragraph text
struct LessonSection: Identifiable {
    let id = UUID()
    let heading: String?
    let body: String
    let signs: [String]   // imageName keys from Assets.xcassets

    init(_ body: String, heading: String? = nil, signs: [String] = []) {
        self.heading = heading
        self.body = body
        self.signs = signs
    }
}

// MARK: - All Lessons

extension Lesson {
    static let all: [Lesson] = [
        gdlProgram, speedLimits, trafficSigns, trafficSignals,
        rightOfWay, distractedDriving, impairedDriving,
        sharingTheRoad, passingAndLanes, parkingRules, winterDriving,
    ]
}
