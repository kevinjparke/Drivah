//
//  DrivahApp.swift
//  Drivah
//
//  Created by Kevin Parke on 04/04/2026.
//

import SwiftUI
import SwiftData

@main
struct DrivahApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Category.self,
            RoadRule.self,
            QuizResult.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
