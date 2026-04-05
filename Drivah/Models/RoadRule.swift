//
//  RoadRule.swift
//  Drivah
//

import Foundation
import SwiftData

@Model
final class RoadRule {
    var id: UUID
    var question: String      // The prompt shown on the flashcard front / quiz question
    var answer: String        // The correct answer (short form)
    var explanation: String   // Longer explanation shown after answering — the "why"
    var choices: [String]     // All multiple-choice options including the correct answer.
                              // SwiftData supports arrays of simple Codable types natively.
    var isLearned: Bool       // User has marked this rule as mastered
    var isSaskatoonSpecific: Bool  // Flag for rules unique to Saskatoon vs general Canada

    // When set, the flashcard front shows this image instead of the question text.
    // The value must match an image set name in Assets.xcassets (e.g. "sign_stop").
    // Optional because most rules are text-only — only sign recognition cards use this.
    var imageName: String?

    var category: Category?

    init(
        id: UUID = UUID(),
        question: String,
        answer: String,
        explanation: String,
        choices: [String],
        isSaskatoonSpecific: Bool = false,
        imageName: String? = nil
    ) {
        self.id = id
        self.question = question
        self.answer = answer
        self.explanation = explanation
        self.choices = choices
        self.isLearned = false
        self.isSaskatoonSpecific = isSaskatoonSpecific
        self.imageName = imageName
    }
}
