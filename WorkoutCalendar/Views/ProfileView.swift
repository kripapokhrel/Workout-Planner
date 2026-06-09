// ProfileView.swift
// WorkoutCalendar

import SwiftUI
import SwiftData
import Charts

struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            if let p = profiles.first {
                ProfileFormView(profile: p)
            } else {
                ProgressView("Setting up profile…")
                    .onAppear { context.insert(UserProfile()) }
            }
        }
    }
}

// MARK: - Profile Form

struct ProfileFormView: View {
    @Bindable var profile: UserProfile
    @Environment(\.modelContext) private var context
    @Query(sort: \WeightEntry.date) private var weightHistory: [WeightEntry]

    @FocusState private var focusedField: Bool

    // Local state — applied to model only on Save
    @State private var weightLbs: Double = 119
    @State private var weightKg:  Double = 54
    @State private var heightFt:  Int    = 5
    @State private var heightIn:  Int    = 0
    @State private var heightCm:  Double = 152
    @State private var saved      = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                tdeeCard
                weightTrendCard
                personalInfoCard
                goalCard
                Spacer(minLength: 24)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focusedField = false }
            }
        }
        .onAppear { loadFromProfile() }
    }

    // MARK: - Load / Save

    private func loadFromProfile() {
        weightKg  = profile.weightKg
        weightLbs = profile.weightKg * 2.20462
        let totalIn = profile.heightCm / 2.54
        heightFt = Int(totalIn / 12)
        heightIn = Int(totalIn.truncatingRemainder(dividingBy: 12))
        heightCm = profile.heightCm
    }

    private func saveProfile() {
        focusedField = false
        applyWeight()
        applyHeight()

        // Log weight entry for trendline (only if weight changed from last entry)
        let lastWeight = weightHistory.last?.weightKg
        if lastWeight == nil || abs((lastWeight ?? 0) - profile.weightKg) > 0.05 {
            context.insert(WeightEntry(weightKg: profile.weightKg))
        }

        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { saved = false }
    }

    private func applyWeight() {
        switch profile.weightUnit {
        case .kg:  profile.weightKg = max(30, min(200, weightKg))
        case .lbs: profile.weightKg = max(30, min(441, weightLbs)) / 2.20462
        }
    }

    private func applyHeight() {
        switch profile.heightUnit {
        case .cm: profile.heightCm = max(100, min(250, heightCm))
        case .ft:
            let totalIn = Double(heightFt) * 12 + Double(heightIn)
            profile.heightCm = max(100, totalIn * 2.54)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("My Profile")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(Color.primaryText)
                Text("TDEE · Mifflin-St Jeor")
                    .font(.subheadline)
                    .foregroundColor(Color.secondaryText)
            }
            Spacer()
            Button(action: saveProfile) {
                HStack(spacing: 6) {
                    Image(systemName: saved ? "checkmark" : "square.and.arrow.down")
                    Text(saved ? "Saved!" : "Save")
                }
                .font(.subheadline.bold())
                .padding(.horizontal, 16).padding(.vertical, 8)
                .background(saved ? Color.brandGreen : Color.brandBlue)
                .foregroundColor(.white)
                .clipShape(Capsule())
                .animation(.spring(response: 0.3), value: saved)
            }
        }
    }

    // MARK: - TDEE Card

    private var tdeeCard: some View {
        VStack(spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Daily Calorie Goal")
                        .font(.subheadline).foregroundColor(.white.opacity(0.85))
                    Text("\(profile.caloricGoal) kcal")
                        .font(.system(size: 40, weight: .bold)).foregroundColor(.white)
                    Text(goalLabel).font(.caption).foregroundColor(.white.opacity(0.75))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 5) {
                    tdeeRow(label: "BMR",  value: "\(Int(profile.bmr)) kcal")
                    tdeeRow(label: "TDEE", value: "\(Int(profile.tdee)) kcal")
                    tdeeRow(label: "×",    value: String(format: "%.3f", profile.activity.multiplier))
                }
            }

            HStack(spacing: 0) {
                MacroTarget(label: "Protein", grams: profile.proteinTarget, color: Color.brandTeal)
                Divider().frame(height: 36).background(Color.white.opacity(0.3))
                MacroTarget(label: "Carbs",   grams: profile.carbTarget,    color: Color.brandGreen)
                Divider().frame(height: 36).background(Color.white.opacity(0.3))
                MacroTarget(label: "Fat",     grams: profile.fatTarget,     color: Color.brandOrange)
            }
            .padding(12)
            .background(Color.white.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Formula shown transparently so user can verify inputs
            Text("10×\(String(format:"%.1f",profile.weightKg))kg + 6.25×\(String(format:"%.0f",profile.heightCm))cm − 5×\(profile.age) \(profile.sex == .male ? "+ 5" : "− 161") = \(Int(profile.bmr)) BMR")
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(20)
        .background(LinearGradient(colors: [Color.brandBlue, Color.brandBlue.opacity(0.7)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Color.brandBlue.opacity(0.35), radius: 12, x: 0, y: 6)
    }

    private var goalLabel: String {
        switch profile.goal {
        case "lose": return "20% deficit · Fat loss"
        case "gain": return "10% surplus · Muscle gain"
        default:     return "Maintenance"
        }
    }

    private func tdeeRow(label: String, value: String) -> some View {
        HStack(spacing: 4) {
            Text(label).font(.caption2).foregroundColor(.white.opacity(0.65))
            Text(value).font(.caption.bold()).foregroundColor(.white)
        }
    }

    // MARK: - Personal Info

    private var personalInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Personal Info", systemImage: "person.fill")
                .font(.system(size: 15, weight: .semibold)).foregroundColor(Color.primaryText)

            VStack(spacing: 0) {
                row("Name") {
                    TextField("Your name", text: $profile.name)
                        .multilineTextAlignment(.trailing).font(.subheadline)
                        .focused($focusedField)
                }
                div

                row("Age") {
                    HStack {
                        Text("\(profile.age) yrs").font(.subheadline).foregroundColor(Color.primaryText)
                        Stepper("", value: $profile.age, in: 10...100).labelsHidden()
                    }
                }
                div

                row("Biological Sex") {
                    Picker("", selection: $profile.sexRaw) {
                        ForEach(BiologicalSex.allCases, id: \.rawValue) { s in
                            Text(s.rawValue).tag(s.rawValue)
                        }
                    }.pickerStyle(.menu)
                }
                div

                // Weight
                row("Weight Unit") {
                    Picker("", selection: $profile.weightUnitRaw) {
                        Text("kg").tag(WeightUnit.kg.rawValue)
                        Text("lbs").tag(WeightUnit.lbs.rawValue)
                    }.pickerStyle(.segmented).frame(width: 100)
                    .onChange(of: profile.weightUnitRaw) { _, _ in
                        weightLbs = profile.weightKg * 2.20462
                        weightKg  = profile.weightKg
                    }
                }
                div

                row("Weight") {
                    if profile.weightUnit == .lbs {
                        HStack {
                            Text(String(format: "%.1f lbs", weightLbs))
                                .font(.subheadline).foregroundColor(Color.primaryText)
                            Stepper("", value: $weightLbs, in: 66...440, step: 0.5)
                                .labelsHidden()
                        }
                    } else {
                        HStack {
                            Text(String(format: "%.1f kg", weightKg))
                                .font(.subheadline).foregroundColor(Color.primaryText)
                            Stepper("", value: $weightKg, in: 30...200, step: 0.5)
                                .labelsHidden()
                        }
                    }
                }
                div

                // Height
                row("Height Unit") {
                    Picker("", selection: $profile.heightUnitRaw) {
                        Text("cm").tag(HeightUnit.cm.rawValue)
                        Text("ft").tag(HeightUnit.ft.rawValue)
                    }.pickerStyle(.segmented).frame(width: 100)
                    .onChange(of: profile.heightUnitRaw) { _, _ in
                        let totalIn = profile.heightCm / 2.54
                        heightFt = Int(totalIn / 12)
                        heightIn = Int(totalIn.truncatingRemainder(dividingBy: 12))
                        heightCm = profile.heightCm
                    }
                }
                div

                row("Height") {
                    if profile.heightUnit == .ft {
                        HStack(spacing: 16) {
                            HStack(spacing: 4) {
                                Text("\(heightFt)").font(.subheadline.bold()).foregroundColor(Color.primaryText)
                                Text("ft").font(.subheadline).foregroundColor(Color.secondaryText)
                                Stepper("", value: $heightFt, in: 3...8).labelsHidden()
                                    .onChange(of: heightFt) { _, _ in applyHeight() }
                            }
                            HStack(spacing: 4) {
                                Text("\(heightIn)").font(.subheadline.bold()).foregroundColor(Color.primaryText)
                                Text("in").font(.subheadline).foregroundColor(Color.secondaryText)
                                Stepper("", value: $heightIn, in: 0...11).labelsHidden()
                                    .onChange(of: heightIn) { _, _ in applyHeight() }
                            }
                        }
                    } else {
                        HStack(spacing: 4) {
                            Text("\(Int(heightCm))").font(.subheadline.bold()).foregroundColor(Color.primaryText)
                            Text("cm").font(.subheadline).foregroundColor(Color.secondaryText)
                            Stepper("", value: $heightCm, in: 100...250, step: 1).labelsHidden()
                                .onChange(of: heightCm) { _, _ in applyHeight() }
                        }
                    }
                }
                div

                row("Activity Level") {
                    Picker("", selection: $profile.activityRaw) {
                        ForEach(ActivityLevel.allCases, id: \.rawValue) { a in
                            Text(a.rawValue).tag(a.rawValue)
                        }
                    }.pickerStyle(.menu)
                }
            }
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)

            Text(profile.activity.description)
                .font(.caption).foregroundColor(Color.secondaryText).padding(.horizontal, 4)

            // Prominent save button under the form
            Button(action: saveProfile) {
                HStack {
                    Image(systemName: saved ? "checkmark.circle.fill" : "square.and.arrow.down")
                    Text(saved ? "Profile Saved!" : "Save Profile & Log Weight")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity).padding()
                .background(saved ? Color.brandGreen : Color.brandBlue)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .animation(.spring(response: 0.3), value: saved)
            }
        }
    }

    // MARK: - Weight Trendline

    private var weightTrendCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Weight History", systemImage: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 15, weight: .semibold)).foregroundColor(Color.primaryText)
                Spacer()
                // Quick log button — saves current weight immediately
                Button(action: logWeightNow) {
                    Label("Log Now", systemImage: "plus.circle.fill")
                        .font(.caption.bold())
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Color.brandBlue.opacity(0.1))
                        .foregroundColor(Color.brandBlue)
                        .clipShape(Capsule())
                }
            }

            if weightHistory.isEmpty {
                Text("Adjust your weight above and tap Log Now to start tracking your progress.")
                    .font(.caption).foregroundColor(Color.secondaryText)
                    .padding(.vertical, 8)
            } else {
                weightChart
                if weightHistory.count >= 2 { weightStats }
                else {
                    Text("Log more weigh-ins to see your trendline.")
                        .font(.caption).foregroundColor(Color.secondaryText)
                }
            }
        }
        .cardStyle()
    }

    private func logWeightNow() {
        applyWeight()
        let lastWeight = weightHistory.last?.weightKg
        if lastWeight == nil || abs((lastWeight ?? 0) - profile.weightKg) > 0.05 {
            context.insert(WeightEntry(weightKg: profile.weightKg))
        }
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { saved = false }
    }

    private var weightChart: some View {
        let unit = profile.weightUnit
        let multiEntry = weightHistory.count >= 2
        return Chart {
            ForEach(weightHistory) { entry in
                let val = unit == .kg ? entry.weightKg : entry.weightKg * 2.20462
                if multiEntry {
                    LineMark(x: .value("Date", entry.date), y: .value("Weight", val))
                        .foregroundStyle(Color.brandBlue)
                        .lineStyle(StrokeStyle(lineWidth: 2.5))
                    AreaMark(x: .value("Date", entry.date), y: .value("Weight", val))
                        .foregroundStyle(Color.brandBlue.opacity(0.08))
                }
                PointMark(x: .value("Date", entry.date), y: .value("Weight", val))
                    .foregroundStyle(Color.brandBlue)
                    .symbolSize(multiEntry ? 40 : 80)
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: max(1, weightHistory.count / 4))) { val in
                AxisValueLabel(format: .dateTime.month().day())
                    .font(.caption2)
            }
        }
        .chartYScale(domain: yDomain)
        .frame(height: 160)
    }

    private var yDomain: ClosedRange<Double> {
        let unit = profile.weightUnit
        let values = weightHistory.map { unit == .kg ? $0.weightKg : $0.weightKg * 2.20462 }
        let mn = (values.min() ?? 50) - 2
        let mx = (values.max() ?? 80) + 2
        return mn...mx
    }

    private var weightStats: some View {
        let unit   = profile.weightUnit
        let vals   = weightHistory.map { unit == .kg ? $0.weightKg : $0.weightKg * 2.20462 }
        let first  = vals.first ?? 0
        let last   = vals.last  ?? 0
        let change = last - first
        let label  = unit == .kg ? "kg" : "lbs"

        return HStack(spacing: 20) {
            WeightStat(label: "Start", value: String(format: "%.1f \(label)", first))
            WeightStat(label: "Current", value: String(format: "%.1f \(label)", last))
            WeightStat(label: "Change",
                       value: String(format: "%+.1f \(label)", change),
                       color: change < 0 ? Color.brandGreen : change > 0 ? Color.brandOrange : Color.secondaryText)
        }
    }

    // MARK: - Goal

    private var goalCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Fitness Goal", systemImage: "target")
                .font(.system(size: 15, weight: .semibold)).foregroundColor(Color.primaryText)
            HStack(spacing: 12) {
                GoalButton(label: "Lose\nWeight", icon: "arrow.down.circle.fill",
                           color: Color.brandOrange, selected: profile.goal == "lose") { profile.goal = "lose" }
                GoalButton(label: "Main-\ntain",   icon: "equal.circle.fill",
                           color: Color.brandBlue,   selected: profile.goal == "maintain") { profile.goal = "maintain" }
                GoalButton(label: "Gain\nMuscle",  icon: "arrow.up.circle.fill",
                           color: Color.brandGreen,  selected: profile.goal == "gain") { profile.goal = "gain" }
            }
        }
    }

    // MARK: - Helpers

    private var div: some View { Divider().padding(.leading, 16) }

    @ViewBuilder
    private func row<C: View>(_ label: String, @ViewBuilder content: () -> C) -> some View {
        HStack {
            Text(label).font(.subheadline).foregroundColor(Color.primaryText)
            Spacer()
            content()
        }
        .padding(.horizontal, 16).padding(.vertical, 13)
    }
}

// MARK: - Supporting views

private struct MacroTarget: View {
    let label: String; let grams: Int; let color: Color
    var body: some View {
        VStack(spacing: 2) {
            Text("\(grams)g").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
            Text(label).font(.caption2).foregroundColor(.white.opacity(0.75))
        }.frame(maxWidth: .infinity)
    }
}

private struct GoalButton: View {
    let label: String; let icon: String; let color: Color
    let selected: Bool; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 24))
                    .foregroundColor(selected ? color : Color.tertiaryText)
                Text(label).font(.caption.bold())
                    .foregroundColor(selected ? color : Color.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 16)
            .background(selected ? color.opacity(0.1) : Color.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: 14)
                .stroke(selected ? color : Color(UIColor.separator), lineWidth: selected ? 2 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}

private struct WeightStat: View {
    let label: String; let value: String
    var color: Color = Color.primaryText
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 14, weight: .bold)).foregroundColor(color)
            Text(label).font(.caption2).foregroundColor(Color.secondaryText)
        }
    }
}
