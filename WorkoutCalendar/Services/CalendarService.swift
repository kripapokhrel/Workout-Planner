// CalendarService.swift
// WorkoutCalendar

import EventKit
import Foundation
import Combine

// MARK: - Errors

enum CalendarError: LocalizedError {
    case permissionDenied
    case calendarNotFound(String)
    case saveFailed(String)

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Calendar access was denied.\nGo to Settings → Privacy & Security → Calendars and enable access for this app."
        case .calendarNotFound(let name):
            return "The '\(name)' calendar was not found.\nPlease create it in Apple Calendar first, then try again."
        case .saveFailed(let msg):
            return "Could not save event: \(msg)"
        }
    }
}

// MARK: - Save result

struct SaveResult {
    let created: Int
    let skipped: Int
    let eventErrors: [String]
}

// MARK: - CalendarService

@MainActor
final class CalendarService: ObservableObject {

    let targetCalendarName: String
    private let store = EKEventStore()
    @Published var authStatus: EKAuthorizationStatus = .notDetermined

    init(calendarName: String = "Fitness") {
        self.targetCalendarName = calendarName
        self.authStatus = EKEventStore.authorizationStatus(for: .event)
    }

    // MARK: - Permission

    var hasAccess: Bool {
        let status = EKEventStore.authorizationStatus(for: .event)
        return status == .fullAccess
    }

    func requestAccess() async -> Bool {
        do {
            let granted = try await store.requestFullAccessToEvents()
            self.authStatus = EKEventStore.authorizationStatus(for: .event)
            return granted
        } catch {
            self.authStatus = .denied
            return false
        }
    }

    // MARK: - Calendar lookup

    var targetCalendar: EKCalendar? {
        store.calendars(for: .event).first { $0.title == targetCalendarName }
    }

    // MARK: - Duplicate detection

    func isDuplicate(title: String, weekday: Weekday) -> Bool {
        guard let cal = targetCalendar else { return false }
        let now  = Date()
        let end  = Calendar.current.date(byAdding: .day, value: 14, to: now)!
        let pred = store.predicateForEvents(withStart: now, end: end, calendars: [cal])
        return store.events(matching: pred).contains { event in
            event.title == title &&
            Calendar.current.component(.weekday, from: event.startDate) == weekday.rawValue
        }
    }

    // MARK: - Create events

    func saveEvents(days: [WorkoutDay], startingFrom startDate: Date) async throws -> SaveResult {
        guard hasAccess else { throw CalendarError.permissionDenied }
        guard let cal = targetCalendar else { throw CalendarError.calendarNotFound(targetCalendarName) }

        var created = 0
        var skipped = 0
        var eventErrors: [String] = []

        for day in days {
            if isDuplicate(title: day.calendarTitle, weekday: day.weekday) {
                skipped += 1
                continue
            }
            do {
                try makeEvent(day: day, calendar: cal, startDate: startDate)
                created += 1
            } catch {
                eventErrors.append("Day \(day.dayNumber) (\(day.splitName)): \(error.localizedDescription)")
            }
        }

        return SaveResult(created: created, skipped: skipped, eventErrors: eventErrors)
    }

    // MARK: - Private event builder

    private func makeEvent(day: WorkoutDay, calendar: EKCalendar, startDate: Date) throws {
        let event      = EKEvent(eventStore: store)
        event.calendar = calendar
        event.title    = day.calendarTitle
        event.notes    = day.calendarDescription

        let cal       = Calendar.current
        let comps     = cal.dateComponents([.weekday], from: startDate)
        let currentWD = comps.weekday ?? 1
        let targetWD  = day.weekday.rawValue
        var daysAhead = targetWD - currentWD
        if daysAhead <= 0 { daysAhead += 7 }

        guard let eventDay = cal.date(byAdding: .day, value: daysAhead, to: startDate) else {
            throw CalendarError.saveFailed("Could not calculate event date.")
        }

        var startComps    = cal.dateComponents([.year, .month, .day], from: eventDay)
        startComps.hour   = day.startHour
        startComps.minute = day.startMinute
        startComps.second = 0

        var endComps    = cal.dateComponents([.year, .month, .day], from: eventDay)
        endComps.hour   = day.endHour
        endComps.minute = day.endMinute
        endComps.second = 0

        guard let start = cal.date(from: startComps),
              let end   = cal.date(from: endComps) else {
            throw CalendarError.saveFailed("Could not build start/end dates.")
        }

        event.startDate       = start
        event.endDate         = end
        event.recurrenceRules = [EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: nil)]
        event.alarms          = [EKAlarm(relativeOffset: 0)]

        try store.save(event, span: .futureEvents, commit: false)
        try store.commit()
    }
}
