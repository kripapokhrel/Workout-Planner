// MainTabView.swift
// WorkoutCalendar

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label("Home",     systemImage: selectedTab == 0 ? "house.fill"  : "house") }
                .tag(0)

            WorkoutsView()
                .tabItem { Label("Workouts", systemImage: "figure.strengthtraining.traditional") }
                .tag(1)

            GoalsView()
                .tabItem { Label("Goals",    systemImage: "target") }
                .tag(2)

            MealsView()
                .tabItem { Label("Meals",    systemImage: "fork.knife") }
                .tag(3)

            ProfileView()
                .tabItem { Label("Profile",  systemImage: selectedTab == 4 ? "person.fill" : "person") }
                .tag(4)
        }
        .tint(Color.brandBlue)
    }
}
