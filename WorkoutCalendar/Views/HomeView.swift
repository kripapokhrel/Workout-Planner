// HomeView.swift
// WorkoutCalendar

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query private var allWorkouts: [WorkoutDayModel]
    @Query private var allGoals:    [GoalModel]
    @Query private var allMeals:    [MealItemModel]
    @Query private var statsArr:    [DailyStatsModel]
    @Query private var profiles:    [UserProfile]

    @StateObject private var health  = HealthKitService()

    private var todayStats: DailyStatsModel {
        if let s = statsArr.first(where: { Calendar.current.isDateInToday($0.date) }) { return s }
        let s = DailyStatsModel(); context.insert(s); return s
    }

    private var profile:       UserProfile? { profiles.first }
    private var calorieGoal:   Int          { profile?.caloricGoal ?? 2000 }

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        return h < 12 ? "Good morning" : h < 17 ? "Good afternoon" : "Good evening"
    }

    private var todayWorkout: WorkoutDayModel? {
        let wd = Calendar.current.component(.weekday, from: Date())
        return allWorkouts.first { $0.weekdayRaw == wd }
    }

    private var todayGoals: [GoalModel] { allGoals.filter { Calendar.current.isDateInToday($0.date) } }
    private var completedGoals: Int { todayGoals.filter { $0.isCompleted }.count }

    private var todayMeals: [MealItemModel] { allMeals.filter { Calendar.current.isDateInToday($0.date) } }
    private var totalCalories: Int { todayMeals.reduce(0) { $0 + $1.calories } }

    private var progressValue: Double {
        let exDone  = allWorkouts.flatMap { $0.exercises }.filter { $0.isCompleted }.count
        let exTotal = allWorkouts.flatMap { $0.exercises }.count
        let total   = exTotal + todayGoals.count
        let done    = exDone  + completedGoals
        return total == 0 ? 0 : Double(done) / Double(total)
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerSection
                    progressCard

                    statsRow
                    waterSection
                    if let w = todayWorkout { nextWorkoutCard(w) }
                    goalsCard
                    mealsCard
                    if HealthKitService.isAvailable { healthCard }
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
        }
        .navigationBarHidden(true)
        .task { await health.requestPermission() }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .font(.subheadline).foregroundColor(Color.secondaryText)
            HStack {
                Text("\(greeting), \(profile?.name.isEmpty == false ? profile!.name : "Kripa") 👋")
                    .font(.system(size: 26, weight: .bold)).foregroundColor(Color.primaryText)
                Spacer()
            }
            Text("Your future self is watching — make them proud.")
                .font(.system(size: 14)).italic().foregroundColor(Color.secondaryText)
        }
    }

    // MARK: - Progress Card

    private var progressCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Today's Progress").font(.subheadline).foregroundColor(.white.opacity(0.85))
                Text("\(Int(progressValue * 100))%")
                    .font(.system(size: 40, weight: .bold)).foregroundColor(.white)
                Text("\(completedGoals) of \(todayGoals.count) tasks complete")
                    .font(.subheadline).foregroundColor(.white.opacity(0.75))
            }
            Spacer()
            ZStack {
                Circle().stroke(Color.white.opacity(0.25), lineWidth: 8).frame(width: 80, height: 80)
                Circle().trim(from: 0, to: progressValue)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 80, height: 80).rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.6), value: progressValue)
                Image(systemName: "flame.fill").font(.system(size: 22)).foregroundColor(.white)
            }
        }
        .padding(20)
        .background(LinearGradient(colors: [Color.brandBlue, Color.brandBlue.opacity(0.75)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Color.brandBlue.opacity(0.35), radius: 12, x: 0, y: 6)
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatTile(icon: "flame.fill",  color: Color.brandOrange,
                     value: "\(totalCalories)/\(calorieGoal)", label: "Cal")
            StatTile(icon: "moon.fill",   color: Color.brandPurple,
                     value: String(format: "%.1fh",
                                   health.sleepHours > 0 ? health.sleepHours : todayStats.sleepHours),
                     label: "Sleep")
            StatTile(icon: "figure.walk", color: Color.brandGreen,
                     value: health.steps > 0 ? "\(health.steps)" : "—",
                     label: "Steps")
        }
    }

    // MARK: - Water Section

    private var waterSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Water Intake", systemImage: "drop.fill")
                    .font(.system(size: 15, weight: .semibold)).foregroundColor(Color.primaryText)
                Spacer()
                Text("\(todayStats.waterMl) / \(todayStats.waterGoalMl) ml")
                    .font(.caption.bold()).foregroundColor(Color.brandTeal)
            }

            AppProgressBar(value: todayStats.progress, color: Color.brandTeal, height: 8)

            // 500ml quick-add tiles
            HStack(spacing: 10) {
                ForEach(0..<4, id: \.self) { i in
                    let filled = i < todayStats.servings
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            if filled { todayStats.waterMl = max(0, todayStats.waterMl - 500) }
                            else      { todayStats.waterMl += 500 }
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: filled ? "drop.fill" : "drop")
                                .font(.system(size: 22))
                                .foregroundColor(filled ? Color.brandTeal : Color(UIColor.systemGray4))
                            Text("500ml").font(.caption2)
                                .foregroundColor(filled ? Color.brandTeal : Color.tertiaryText)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(filled ? Color.brandTeal.opacity(0.1) : Color(UIColor.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                // Extra add button beyond 4 servings
                Button {
                    withAnimation { todayStats.waterMl += 500 }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22)).foregroundColor(Color.brandTeal)
                        Text("Add").font(.caption2).foregroundColor(Color.brandTeal)
                    }
                    .frame(maxWidth: 60).padding(.vertical, 12)
                }
            }

            if todayStats.servings > 0 {
                Text("🎉 \(todayStats.servings) × 500ml = \(todayStats.waterMl)ml today")
                    .font(.caption).foregroundColor(Color.brandTeal)
            }
        }
        .cardStyle()
    }

    // MARK: - Health Card

    private var healthCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Apple Health", systemImage: "heart.fill")
                    .font(.system(size: 15, weight: .semibold)).foregroundColor(Color.primaryText)
                Spacer()
                Button { Task { await health.fetchAll() } } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.caption.bold()).foregroundColor(Color.brandBlue)
                }
            }
            HStack(spacing: 12) {
                HealthTile(icon: "figure.walk",  color: Color.brandGreen,
                           value: "\(health.steps)",               label: "Steps")
                HealthTile(icon: "flame.fill",   color: Color.brandOrange,
                           value: "\(health.activeCalories) kcal",
                           label: "Active Cal")
                HealthTile(icon: "heart.fill",   color: .red,
                           value: health.restingHR > 0 ? "\(health.restingHR) bpm" : "—",
                           label: "Resting HR")
            }
        }
        .cardStyle()
    }

    // MARK: - Cards

    private func nextWorkoutCard(_ workout: WorkoutDayModel) -> some View {
        HStack(spacing: 14) {
            IconBadge(systemName: "bolt.fill", color: Color.brandBlue)
            VStack(alignment: .leading, spacing: 3) {
                Text("Today's Workout").font(.caption).foregroundColor(Color.secondaryText)
                Text(workout.splitName).font(.system(size: 16, weight: .semibold)).foregroundColor(Color.primaryText)
                Text(workout.timeDisplay).font(.caption).foregroundColor(Color.secondaryText)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption.bold()).foregroundColor(Color.tertiaryText)
        }
        .cardStyle()
    }

    private var goalsCard: some View {
        HStack(spacing: 14) {
            IconBadge(systemName: "target", color: Color.brandGreen)
            VStack(alignment: .leading, spacing: 6) {
                Text("Today's Goals").font(.caption).foregroundColor(Color.secondaryText)
                AppProgressBar(value: todayGoals.isEmpty ? 0 : Double(completedGoals) / Double(todayGoals.count))
                    .frame(height: 5)
                Text(todayGoals.first(where: { $0.isTopPriority })?.title ?? "No top priority set")
                    .font(.caption).foregroundColor(Color.secondaryText).lineLimit(1)
            }
            Spacer()
            Text("\(completedGoals)/\(todayGoals.count) done").font(.caption.bold()).foregroundColor(Color.brandGreen)
        }
        .cardStyle()
    }

    private var mealsCard: some View {
        HStack(spacing: 14) {
            IconBadge(systemName: "fork.knife", color: Color.brandOrange)
            VStack(alignment: .leading, spacing: 3) {
                Text("Meals Planned").font(.caption).foregroundColor(Color.secondaryText)
                Text("\(todayMeals.count) meals · \(totalCalories)/\(calorieGoal) kcal")
                    .font(.system(size: 16, weight: .semibold)).foregroundColor(Color.primaryText)
            }
            Spacer()
        }
        .cardStyle()
    }

}

// MARK: - Supporting tiles

private struct StatTile: View {
    let icon: String; let color: Color; let value: String; let label: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).font(.system(size: 16)).foregroundColor(color)
            Text(value).font(.system(size: 18, weight: .bold)).foregroundColor(Color.primaryText).minimumScaleFactor(0.7)
            Text(label).font(.caption).foregroundColor(Color.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(14)
        .background(color.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}

private struct HealthTile: View {
    let icon: String; let color: Color; let value: String; let label: String
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 18)).foregroundColor(color)
            Text(value).font(.system(size: 13, weight: .bold)).foregroundColor(Color.primaryText).minimumScaleFactor(0.7)
            Text(label).font(.caption2).foregroundColor(Color.secondaryText)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .background(color.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
