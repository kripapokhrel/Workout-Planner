// WorkoutCalendarApp.swift
// WorkoutCalendar

import SwiftUI
import SwiftData

@main
struct WorkoutCalendarApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [
            WorkoutDayModel.self,
            ExerciseModel.self,
            GoalModel.self,
            MealItemModel.self,
            DailyStatsModel.self,
            UserProfile.self,
            WeightEntry.self
        ])
    }
}
