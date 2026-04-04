//
//  QuizResult.swift
//  Drivah
//

import Foundation
import SwiftData

@Model
final class QuizResult {
    var id: UUID
    var date: Date
    var score: Int           // Number of correct answers
    var totalQuestions: Int
    var categoryName: String // Stored as a plain String rather than a Category relationship.
                             // Quiz results are historical records — we don't want a deleted
                             // category to cascade-delete the user's score history.

    init(score: Int, totalQuestions: Int, categoryName: String) {
        self.id = UUID()
        self.date = Date()
        self.score = score
        self.totalQuestions = totalQuestions
        self.categoryName = categoryName
    }

    // Computed properties for display convenience
    var percentage: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(score) / Double(totalQuestions) * 100
    }

    var passed: Bool {
        percentage >= 80  // SGI (Saskatchewan) requires 80% to pass the knowledge test
    }
}
