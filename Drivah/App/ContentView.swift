//
//  ContentView.swift
//  Drivah
//

import SwiftUI

// ContentView is the root of the view hierarchy — think of it as your top-level
// App component in React. Its only job is to render the tab bar.
struct ContentView: View {

    // @State is the simplest form of local state in SwiftUI — equivalent to useState.
    // It's owned by this view and triggers a re-render when it changes.
    // We store which tab is selected so we can control it programmatically if needed.
    @State private var selectedTab: Tab = .home

    var body: some View {
        // TabView is UIKit's UITabBarController wrapped for SwiftUI.
        // The `selection` binding keeps selectedTab in sync with what the user taps.
        // A binding (the $ prefix) is a two-way connection to state — like a controlled
        // input in React where value={x} onChange={setX} are combined into one prop.
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(Tab.home)

            StudyView()
                .tabItem {
                    Label("Study", systemImage: "rectangle.stack.fill")
                }
                .tag(Tab.study)

            SignsReferenceView()
                .tabItem {
                    Label("Signs", systemImage: "exclamationmark.triangle.fill")
                }
                .tag(Tab.signs)

            QuizView()
                .tabItem {
                    Label("Quiz", systemImage: "checkmark.circle.fill")
                }
                .tag(Tab.quiz)

            ProgressView()
                .tabItem {
                    Label("Progress", systemImage: "chart.bar.fill")
                }
                .tag(Tab.progress)
        }
    }
}

// An enum with a raw String value is a clean way to identify tabs.
// Using an enum instead of Int tags means the compiler catches typos —
// there's no equivalent of this safety in a JavaScript switch statement.
enum Tab: String {
    case home, study, signs, quiz, progress
}

#Preview {
    ContentView()
}
