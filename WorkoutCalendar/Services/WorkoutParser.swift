// WorkoutParser.swift
// WorkoutCalendar
//
// Handles:
//   WORKOUT SPLIT:   "Day 1: Lower Body A"  or  "Monday: Push"
//   EXERCISES headers:
//     "Day 1 — Lower Body A (Glute Focus):"
//     "Day 1 - Lower Body A:"
//     "PUSH DAY"  (ALL CAPS legacy)
//   Exercise lines:  "- Hip Thrusts | 3x15"  or  "Hip Thrusts | 3x15"

import Foundation

enum WorkoutParser {

    // MARK: - Public

    static func parse(
        text: String,
        startWeekday: Weekday,
        startHour: Int    = 14,
        startMinute: Int  = 0,
        endHour: Int      = 15,
        endMinute: Int    = 0
    ) -> ParseResult {

        var warnings: [String] = []
        var errors:   [String] = []

        let sections = parseSections(text: text)

        let splitEntries = parseSplit(lines: sections["WORKOUT SPLIT"] ?? [])
        if splitEntries.isEmpty {
            errors.append("No workout days found. Make sure your note has a WORKOUT SPLIT section with lines like 'Day 1: Lower Body A'.")
            return ParseResult(days: [], warnings: warnings, errors: errors)
        }

        let allSplitNames = Set(splitEntries.values)
        let exerciseMap   = parseExercises(
            lines: sections["EXERCISES"] ?? [],
            splitNames: allSplitNames
        )

        var days: [WorkoutDay] = []
        for dayNum in splitEntries.keys.sorted() {
            guard let splitName = splitEntries[dayNum] else { continue }
            let weekday   = startWeekday.weekday(forDayNumber: dayNum)
            let exercises = exerciseMap[splitName] ?? []

            if exercises.isEmpty {
                warnings.append("Day \(dayNum) (\(splitName)): no exercises found — check that your EXERCISES header matches the split name exactly.")
            }

            days.append(WorkoutDay(
                dayNumber:   dayNum,
                splitName:   splitName,
                exercises:   exercises,
                weekday:     weekday,
                startHour:   startHour,
                startMinute: startMinute,
                endHour:     endHour,
                endMinute:   endMinute
            ))
        }

        return ParseResult(days: days, warnings: warnings, errors: errors)
    }

    // MARK: - Section splitting

    private static let sectionHeaders: Set<String> = ["WORKOUT SPLIT", "WORKOUT TIME", "EXERCISES"]

    private static func parseSections(text: String) -> [String: [String]] {
        var sections:       [String: [String]] = [:]
        var currentSection: String?             = nil
        var currentLines:   [String]            = []

        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            guard !line.isEmpty else { continue }

            if sectionHeaders.contains(line.uppercased()) {
                if let sec = currentSection { sections[sec] = currentLines }
                currentSection = line.uppercased()
                currentLines   = []
            } else {
                currentLines.append(line)
            }
        }
        if let sec = currentSection { sections[sec] = currentLines }
        return sections
    }

    // MARK: - WORKOUT SPLIT

    private static let namedDayOrder: [String: Int] = [
        "monday": 1, "tuesday": 2, "wednesday": 3,
        "thursday": 4, "friday": 5, "saturday": 6, "sunday": 7
    ]

    private static func parseSplit(lines: [String]) -> [Int: String] {
        var result: [Int: String] = [:]
        for line in lines {
            guard line.contains(":") else { continue }
            let parts = line.split(separator: ":", maxSplits: 1)
                            .map { $0.trimmingCharacters(in: .whitespaces) }
            guard parts.count == 2, !parts[1].isEmpty else { continue }
            let key = parts[0]; let value = parts[1]

            if let num = dayNumber(from: key) {
                result[num] = value
            } else if let num = namedDayOrder[key.lowercased()] {
                result[num] = value
            }
        }
        return result
    }

    private static func dayNumber(from string: String) -> Int? {
        guard let match = string.range(of: #"^[Dd]ay\s+(\d+)$"#, options: .regularExpression) else { return nil }
        return Int(String(string[match]).components(separatedBy: .whitespaces).last ?? "")
    }

    // MARK: - EXERCISES
    // Key insight: store exercises keyed by the EXACT split name from WORKOUT SPLIT
    // so lookup never fails due to case/punctuation differences.

    private static let dayHeaderRegex = try! NSRegularExpression(
        pattern: #"^[Dd]ay\s+\d+\s*[—\-–]\s*(.+?)(?:\s*\(.*?\))?\s*:?\s*$"#
    )

    private static func parseExercises(lines: [String], splitNames: Set<String>) -> [String: [Exercise]] {
        // Build a normalised lookup: normalise(splitName) → original splitName
        var normLookup: [String: String] = [:]
        for name in splitNames { normLookup[normalise(name)] = name }

        var result:     [String: [Exercise]] = [:]
        var currentKey: String?               = nil

        for line in lines {
            // Day-style header
            let nsRange = NSRange(line.startIndex..., in: line)
            if let match = dayHeaderRegex.firstMatch(in: line, range: nsRange),
               let r = Range(match.range(at: 1), in: line) {
                let captured = String(line[r]).trimmingCharacters(in: .whitespaces)
                currentKey = findBestMatch(for: captured, in: normLookup)
                if let k = currentKey { result[k] = result[k] ?? [] }
                continue
            }

            // ALL-CAPS header (legacy)
            if line == line.uppercased() && !line.contains("|")
                && !line.hasPrefix("FINISHER") && !line.hasPrefix("ACTIVE REST") {
                currentKey = findBestMatch(for: line, in: normLookup)
                if let k = currentKey { result[k] = result[k] ?? [] }
                continue
            }

            // Exercise line
            if let k = currentKey {
                let cleaned = line.replacingOccurrences(
                    of: #"^[-•]\s+"#, with: "", options: .regularExpression
                ).trimmingCharacters(in: .whitespaces)
                if !cleaned.isEmpty { result[k, default: []].append(Exercise(raw: cleaned)) }
            }
        }

        return result
    }

    /// Strip punctuation, lowercase, collapse spaces for fuzzy matching
    private static func normalise(_ s: String) -> String {
        s.lowercased()
         .replacingOccurrences(of: #"[^a-z0-9\s]"#, with: "", options: .regularExpression)
         .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
         .trimmingCharacters(in: .whitespaces)
    }

    private static func findBestMatch(for text: String, in lookup: [String: String]) -> String? {
        let normText = normalise(text)

        // 1. Exact normalised match
        if let v = lookup[normText] { return v }

        // 2. Substring in either direction
        for (key, value) in lookup {
            if normText.contains(key) || key.contains(normText) { return value }
        }

        // 3. Any significant word overlap (words > 2 chars)
        let words = normText.split(separator: " ").map(String.init).filter { $0.count > 2 }
        for (key, value) in lookup {
            if words.contains(where: { key.contains($0) }) { return value }
        }

        return nil
    }
}
