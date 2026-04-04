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

    // The many side of the Category → RoadRule relationship.
    // `var category: Category?` is optional because a rule could theoretically be uncategorized.
    // SwiftData infers the inverse of the @Relationship we declared on Category.rules.
    var category: Category?

    init(
        id: UUID = UUID(),
        question: String,
        answer: String,
        explanation: String,
        choices: [String],
        isSaskatoonSpecific: Bool = false
    ) {
        self.id = id
        self.question = question
        self.answer = answer
        self.explanation = explanation
        self.choices = choices
        self.isLearned = false
        self.isSaskatoonSpecific = isSaskatoonSpecific
    }
}
