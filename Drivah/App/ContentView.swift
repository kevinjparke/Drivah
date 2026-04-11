//
//  ContentView.swift
//  Drivah
//

import SwiftUI

// ContentView is the root of the view hierarchy — think of it as your top-level
// App component in React. Its only job is to render the tab bar.
struct ContentView: View {

    // @AppStorage is a property wrapper that reads/writes UserDefaults automatically.
    // It's like @State but persistent across app launches — equivalent to
    // reading from localStorage on every render and writing on every change.
    // When `hasCompletedOnboarding` flips to true inside OnboardingView,
    // this view re-renders and the .fullScreenCover dismisses itself.
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var selectedTab: Tab = .home

    var body: some View {
        // TabView is UIKit's UITabBarController wrapped for SwiftUI.
        // The `selection` binding keeps selectedTab in sync with what the user taps.
        // A binding (the $ prefix) is a two-way connection to state — like a controlled
        // input in React where value={x} onChange={setX} are combined into one prop.
        TabView(selection: $selectedTab) {
            // .fullScreenCover presents a modal that covers the entire screen.
            // The `isPresented` binding means it shows when the bool is true
            // and dismisses automatically when OnboardingView sets it to false.
            // We attach it to the TabView so it sits above all tabs cleanly.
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
        .fullScreenCover(isPresented: Binding(
            get: { !hasCompletedOnboarding },
            set: { hasCompletedOnboarding = !$0 }
        )) {
            OnboardingView()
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
