// AppModels.swift
// WorkoutCalendar

import Foundation
import SwiftData

// MARK: - Workout

@Model
final class WorkoutDayModel {
    var dayNumber:   Int
    var splitName:   String
    var weekdayRaw:  Int
    var startHour:   Int
    var startMinute: Int
    var endHour:     Int
    var endMinute:   Int
    var colorHex:    String
    @Relationship(deleteRule: .cascade)
    var exercises:   [ExerciseModel] = []

    init(dayNumber: Int, splitName: String, weekdayRaw: Int,
         startHour: Int = 14, startMinute: Int = 0,
         endHour: Int = 15, endMinute: Int = 0,
         colorHex: String = "#3B7DD8") {
        self.dayNumber   = dayNumber
        self.splitName   = splitName
        self.weekdayRaw  = weekdayRaw
        self.startHour   = startHour
        self.startMinute = startMinute
        self.endHour     = endHour
        self.endMinute   = endMinute
        self.colorHex    = colorHex
    }

    var weekday: Weekday { Weekday(rawValue: weekdayRaw) ?? .monday }
    var isToday: Bool { Calendar.current.component(.weekday, from: Date()) == weekdayRaw }
    var completedCount: Int { exercises.filter { $0.isCompleted }.count }
    var totalCount:     Int { exercises.count }
    var progress: Double { totalCount == 0 ? 0 : Double(completedCount) / Double(totalCount) }

    var timeDisplay: String {
        func fmt(_ h: Int, _ m: Int) -> String {
            let p = h < 12 ? "AM" : "PM"
            let h2 = h == 0 ? 12 : (h > 12 ? h - 12 : h)
            return String(format: "%d:%02d %@", h2, m, p)
        }
        return "\(fmt(startHour, startMinute)) · \(durationMinutes) min"
    }

    var durationMinutes: Int {
        (endHour * 60 + endMinute) - (startHour * 60 + startMinute)
    }

    static let badgeColors: [String] = [
        "#3B7DD8", "#4CAF7D", "#E89A3C", "#9B7ED8", "#4BB5B0", "#D86B6B"
    ]
}

@Model
final class ExerciseModel {
    var name:        String
    var setsReps:    String?
    var isCompleted: Bool
    var order:       Int

    init(name: String, setsReps: String? = nil, order: Int = 0) {
        self.name        = name
        self.setsReps    = setsReps
        self.isCompleted = false
        self.order       = order
    }

    var setsFormatted: String? {
        setsReps?.replacingOccurrences(of: "x", with: " × ")
    }
}

// MARK: - Goals

@Model
final class GoalModel {
    var title:         String
    var isCompleted:   Bool
    var isTopPriority: Bool
    var date:          Date
    var order:         Int

    init(title: String, isTopPriority: Bool = false,
         date: Date = Calendar.current.startOfDay(for: Date()), order: Int = 0) {
        self.title         = title
        self.isCompleted   = false
        self.isTopPriority = isTopPriority
        self.date          = date
        self.order         = order
    }
}

// MARK: - Meals

enum MealType: String, Codable, CaseIterable {
    case breakfast = "Breakfast"
    case lunch     = "Lunch"
    case dinner    = "Dinner"
    case snack     = "Snack"

    var icon: String {
        switch self {
        case .breakfast: return "cup.and.saucer.fill"
        case .lunch:     return "sun.max.fill"
        case .dinner:    return "moon.fill"
        case .snack:     return "fork.knife"
        }
    }

    var color: String {
        switch self {
        case .breakfast: return "#E89A3C"
        case .lunch:     return "#4CAF7D"
        case .dinner:    return "#3B7DD8"
        case .snack:     return "#9B7ED8"
        }
    }
}

@Model
final class MealItemModel {
    var mealTypeRaw: String
    var name:        String
    var protein:     Double
    var carbs:       Double
    var fat:         Double
    var tag:         String?
    var date:        Date
    var order:       Int

    init(mealType: MealType, name: String,
         protein: Double = 0, carbs: Double = 0, fat: Double = 0,
         tag: String? = nil,
         date: Date = Calendar.current.startOfDay(for: Date()),
         order: Int = 0) {
        self.mealTypeRaw = mealType.rawValue
        self.name        = name
        self.protein     = protein
        self.carbs       = carbs
        self.fat         = fat
        self.tag         = tag
        self.date        = date
        self.order       = order
    }

    var mealType: MealType { MealType(rawValue: mealTypeRaw) ?? .breakfast }

    /// Calories calculated from macros: protein×4 + carbs×4 + fat×9
    var calories: Int { Int(protein * 4 + carbs * 4 + fat * 9) }
}

// MARK: - Daily Stats (water in ml)

@Model
final class DailyStatsModel {
    var date:        Date
    var waterMl:     Int      // total ml consumed today
    var waterGoalMl: Int      // daily goal in ml (default 2000ml)
    var sleepHours:  Double

    init(date: Date = Calendar.current.startOfDay(for: Date()),
         waterGoalMl: Int = 2000) {
        self.date        = date
        self.waterMl     = 0
        self.waterGoalMl = waterGoalMl
        self.sleepHours  = 0
    }

    /// Number of 500ml servings logged
    var servings: Int { waterMl / 500 }
    var progress: Double { Double(waterMl) / Double(waterGoalMl) }
}

// MARK: - User Profile (for TDEE)

enum BiologicalSex: String, Codable, CaseIterable {
    case male   = "Male"
    case female = "Female"
}

enum ActivityLevel: String, Codable, CaseIterable {
    case sedentary    = "Sedentary"
    case light        = "Lightly Active"
    case moderate     = "Moderately Active"
    case active       = "Active"
    case veryActive   = "Very Active"

    var description: String {
        switch self {
        case .sedentary:  return "Little or no exercise"
        case .light:      return "Exercise 1–3 days/week"
        case .moderate:   return "Exercise 3–5 days/week"
        case .active:     return "Hard exercise 6–7 days/week"
        case .veryActive: return "Very hard exercise + physical job"
        }
    }

    var multiplier: Double {
        switch self {
        case .sedentary:  return 1.200
        case .light:      return 1.375
        case .moderate:   return 1.550
        case .active:     return 1.725
        case .veryActive: return 1.900
        }
    }
}

enum WeightUnit: String, Codable, CaseIterable { case kg, lbs }
enum HeightUnit: String, Codable, CaseIterable { case cm, ft }

@Model
final class UserProfile {
    var name:             String
    var age:              Int
    var weightKg:         Double    // always stored in kg
    var heightCm:         Double    // always stored in cm
    var sexRaw:           String
    var activityRaw:      String
    var weightUnitRaw:    String
    var heightUnitRaw:    String
    var goal:             String    // "maintain", "lose", "gain"

    init() {
        self.name          = ""
        self.age           = 25
        self.weightKg      = 70
        self.heightCm      = 170
        self.sexRaw        = BiologicalSex.female.rawValue
        self.activityRaw   = ActivityLevel.moderate.rawValue
        self.weightUnitRaw = WeightUnit.kg.rawValue
        self.heightUnitRaw = HeightUnit.cm.rawValue
        self.goal          = "maintain"
    }

    var sex:          BiologicalSex { BiologicalSex(rawValue: sexRaw) ?? .female }
    var activity:     ActivityLevel { ActivityLevel(rawValue: activityRaw) ?? .moderate }
    var weightUnit:   WeightUnit    { WeightUnit(rawValue: weightUnitRaw) ?? .kg }
    var heightUnit:   HeightUnit    { HeightUnit(rawValue: heightUnitRaw) ?? .cm }

    // MARK: TDEE — Mifflin-St Jeor equation

    /// Basal Metabolic Rate
    var bmr: Double {
        let w = weightKg
        let h = heightCm
        let a = Double(age)
        switch sex {
        case .male:   return 10 * w + 6.25 * h - 5 * a + 5
        case .female: return 10 * w + 6.25 * h - 5 * a - 161
        }
    }

    /// Total Daily Energy Expenditure
    var tdee: Double { bmr * activity.multiplier }

    /// Caloric goal adjusted for goal
    var caloricGoal: Int {
        switch goal {
        case "lose":  return Int(tdee * 0.80)
        case "gain":  return Int(tdee * 1.10)
        default:      return Int(tdee)
        }
    }

    // Macro targets (30% protein / 45% carbs / 25% fat by calories)
    var proteinTarget: Int { Int(Double(caloricGoal) * 0.30 / 4) }
    var carbTarget:    Int { Int(Double(caloricGoal) * 0.45 / 4) }
    var fatTarget:     Int { Int(Double(caloricGoal) * 0.25 / 9) }

    // Display helpers
    var weightDisplay: String {
        switch weightUnit {
        case .kg:  return String(format: "%.1f kg", weightKg)
        case .lbs: return String(format: "%.1f lbs", weightKg * 2.20462)
        }
    }

    var heightDisplay: String {
        switch heightUnit {
        case .cm: return String(format: "%.0f cm", heightCm)
        case .ft:
            let totalIn = heightCm / 2.54
            let ft = Int(totalIn / 12)
            let inch = Int(totalIn.truncatingRemainder(dividingBy: 12))
            return "\(ft)'\(inch)\""
        }
    }
}

// MARK: - Weight History

@Model
final class WeightEntry {
    var date:     Date
    var weightKg: Double   // always stored in kg
    var note:     String

    init(weightKg: Double, note: String = "", date: Date = Date()) {
        self.date     = date
        self.weightKg = weightKg
        self.note     = note
    }

    func displayWeight(unit: WeightUnit) -> String {
        switch unit {
        case .kg:  return String(format: "%.1f kg",  weightKg)
        case .lbs: return String(format: "%.1f lbs", weightKg * 2.20462)
        }
    }
}
