// WorkoutViewModel.swift
// WorkoutCalendar

import Foundation
import EventKit
import SwiftUI
import Combine

// MARK: - App flow state

enum AppScreen: Equatable {
    case input
    case preview
    case saving
    case success(created: Int, skipped: Int)
    case permissionDenied
    case error(String)

    static func == (lhs: AppScreen, rhs: AppScreen) -> Bool {
        switch (lhs, rhs) {
        case (.input, .input), (.preview, .preview),
             (.saving, .saving), (.permissionDenied, .permissionDenied):
            return true
        case (.success(let a, let b), .success(let c, let d)):
            return a == c && b == d
        case (.error(let a), .error(let b)):
            return a == b
        default:
            return false
        }
    }
}

// MARK: - ViewModel

@MainActor
final class WorkoutViewModel: ObservableObject {

    // ── Inputs ────────────────────────────────────────────────────────────
    @Published var workoutText:   String  = ""
    @Published var startWeekday:  Weekday = .monday
    @Published var startDate:     Date    = Date()
    @Published var startHour:     Int     = 14
    @Published var startMinute:   Int     = 0
    @Published var endHour:       Int     = 15
    @Published var endMinute:     Int     = 0

    // ── Outputs ───────────────────────────────────────────────────────────
    @Published var screen:        AppScreen    = .input
    @Published var parsedDays:    [WorkoutDay] = []
    @Published var parseWarnings: [String]     = []

    // ── Dependencies ──────────────────────────────────────────────────────
    let calendarService: CalendarService

    init() {
        self.calendarService = CalendarService()
    }

    // MARK: - Parse

    func parseWorkout() {
        let result = WorkoutParser.parse(
            text:         workoutText,
            startWeekday: startWeekday,
            startHour:    startHour,
            startMinute:  startMinute,
            endHour:      endHour,
            endMinute:    endMinute
        )

        parseWarnings = result.warnings

        if !result.isValid {
            screen = .error(result.errors.first ?? "Could not parse any workout days.")
            return
        }

        parsedDays = result.days
        screen     = .preview
    }

    // MARK: - Save to Calendar

    func saveToCalendar() async {
        screen = .saving

        if !calendarService.hasAccess {
            let granted = await calendarService.requestAccess()
            if !granted {
                screen = .permissionDenied
                return
            }
        }

        do {
            let result = try await calendarService.saveEvents(
                days: parsedDays,
                startingFrom: startDate
            )
            if !result.eventErrors.isEmpty {
                parseWarnings += result.eventErrors
            }
            screen = .success(created: result.created, skipped: result.skipped)
        } catch let err as CalendarError {
            if case .permissionDenied = err {
                screen = .permissionDenied
            } else {
                screen = .error(err.localizedDescription)
            }
        } catch {
            screen = .error(error.localizedDescription)
        }
    }

    // MARK: - Navigation

    func goBack()       { screen = .input }
    func backToPreview(){ screen = .preview }

    func reset() {
        workoutText   = ""
        parsedDays    = []
        parseWarnings = []
        screen        = .input
    }

    // MARK: - Helpers

    var calendarName: String { calendarService.targetCalendarName }

    var previewSummary: String {
        guard !parsedDays.isEmpty else { return "" }
        let days = parsedDays.map { String($0.weekday.name.prefix(3)) }.joined(separator: ", ")
        let time = parsedDays.first?.timeRangeDisplay ?? ""
        return "\(parsedDays.count) day\(parsedDays.count == 1 ? "" : "s") · \(days) · \(time)"
    }
}
