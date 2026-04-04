//
//  DrivahApp.swift
//  Drivah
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
                // .onAppear is like useEffect(() => {}, []) — runs once when the view mounts.
                // We reach into the container's mainContext to run the seeder.
                // mainContext is the main-thread ModelContext — safe to use for UI-driven reads/writes.
                .onAppear {
                    DataSeeder.seedIfNeeded(context: sharedModelContainer.mainContext)
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
