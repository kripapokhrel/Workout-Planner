// Models.swift
// WorkoutCalendar
//
// Lightweight value types used by WorkoutParser and the import flow.
// (Separate from AppModels.swift which defines the SwiftData persistent models.)

import Foundation

// MARK: - Exercise (value type for parsing)

struct Exercise: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let setsReps: String?
    let raw: String

    init(raw: String) {
        self.raw = raw
        if raw.contains("|") {
            let parts = raw.split(separator: "|", maxSplits: 1)
                           .map { $0.trimmingCharacters(in: .whitespaces) }
            self.name     = parts[0]
            self.setsReps = parts.count > 1 ? parts[1] : nil
        } else {
            self.name     = raw
            self.setsReps = nil
        }
    }

    var formatted: String {
        if let sr = setsReps { return "\(name) - \(sr)" }
        return name
    }
}

// MARK: - WorkoutDay (value type for parsing)

struct WorkoutDay: Identifiable {
    let id = UUID()
    let dayNumber:   Int
    let splitName:   String
    let exercises:   [Exercise]
    var weekday:     Weekday
    var startHour:   Int
    var startMinute: Int
    var endHour:     Int
    var endMinute:   Int

    var calendarTitle: String { splitName }

    var timeRangeDisplay: String {
        func fmt(_ h: Int, _ m: Int) -> String {
            let period = h < 12 ? "AM" : "PM"
            let h12    = h == 0 ? 12 : (h > 12 ? h - 12 : h)
            return String(format: "%d:%02d %@", h12, m, period)
        }
        return "\(fmt(startHour, startMinute)) – \(fmt(endHour, endMinute))"
    }

    var calendarDescription: String {
        guard !exercises.isEmpty else { return splitName.uppercased() }
        var lines = [splitName.uppercased(), ""]
        for ex in exercises { lines.append("* \(ex.formatted)") }
        return lines.joined(separator: "\n")
    }
}

// MARK: - Weekday

enum Weekday: Int, CaseIterable, Identifiable, Hashable {
    case sunday    = 1
    case monday    = 2
    case tuesday   = 3
    case wednesday = 4
    case thursday  = 5
    case friday    = 6
    case saturday  = 7

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .sunday:    return "Sunday"
        case .monday:    return "Monday"
        case .tuesday:   return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday:  return "Thursday"
        case .friday:    return "Friday"
        case .saturday:  return "Saturday"
        }
    }

    func weekday(forDayNumber n: Int) -> Weekday {
        let index = (self.rawValue - 1 + n - 1) % 7
        return Weekday(rawValue: index + 1) ?? .monday
    }
}

// MARK: - ParseResult

struct ParseResult {
    let days:     [WorkoutDay]
    let warnings: [String]
    let errors:   [String]
    var isValid:  Bool { !days.isEmpty }
}
