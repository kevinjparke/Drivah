//
//  Category.swift
//  Drivah
//

import Foundation
import SwiftData

// @Model is SwiftData's equivalent of a Mongoose schema decorator.
// It tells SwiftData to persist this class to disk and track changes to it.
// `final` is a Swift performance hint — it means this class can't be subclassed.
@Model
final class Category {
    // SwiftData automatically generates a persistent identifier under the hood,
    // but we keep our own UUID so we can reference categories in seed data easily.
    var id: UUID
    var name: String
    var icon: String       // SF Symbol name, e.g. "stop.fill" — Apple's built-in icon library
    var colorHex: String   // Hex string so we can store color as plain data, e.g. "#E74C3C"
    var order: Int         // Controls display order in the UI

    // @Relationship tells SwiftData this is a one-to-many link to RoadRule.
    // deleteRule: .cascade means if a Category is deleted, all its RoadRules are too.
    // This is equivalent to `{ onDelete: 'cascade' }` in a SQL foreign key or
    // a Mongoose pre-remove hook that cleans up child documents.
    @Relationship(deleteRule: .cascade)
    var rules: [RoadRule] = []

    init(id: UUID = UUID(), name: String, icon: String, colorHex: String, order: Int) {
        self.id = id
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
        self.order = order
    }

    // Computed properties work exactly like JavaScript getters.
    // These are NOT stored in the database — they're derived at runtime.
    var learnedCount: Int {
        rules.filter { $0.isLearned }.count
    }

    var progress: Double {
        guard !rules.isEmpty else { return 0 }
        return Double(learnedCount) / Double(rules.count)
    }
}
