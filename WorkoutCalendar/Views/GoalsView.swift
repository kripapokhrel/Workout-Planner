// GoalsView.swift
// WorkoutCalendar

import SwiftUI
import SwiftData

struct GoalsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \GoalModel.order) private var allGoals: [GoalModel]

    private var todayGoals: [GoalModel] { allGoals.filter { Calendar.current.isDateInToday($0.date) } }
    private var completed:  Int { todayGoals.filter { $0.isCompleted }.count }
    private var total:      Int { todayGoals.count }
    private var progress:   Double { total == 0 ? 0 : Double(completed) / Double(total) }
    private var topPriority: GoalModel? { todayGoals.first { $0.isTopPriority } }

    @State private var newGoalText = ""

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Daily Goals")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(Color.primaryText)
                        Text("\(completed) of \(total) complete")
                            .font(.subheadline)
                            .foregroundColor(Color.secondaryText)
                    }

                    AppProgressBar(value: progress, color: Color.brandGreen, height: 8)

                    if let tp = topPriority { topPriorityCard(tp) }

                    VStack(spacing: 10) {
                        ForEach(todayGoals) { goal in
                            GoalRow(goal: goal) { context.delete(goal) }
                        }
                    }

                    addGoalRow

                    if completed > 0 { crushedBanner }

                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
        }
    }

    private func topPriorityCard(_ goal: GoalModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "star").font(.caption.bold()).foregroundColor(Color.brandOrange)
                Text("Top Priority Today").font(.caption.bold()).foregroundColor(Color.brandOrange)
            }
            Text(goal.title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.primaryText)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.brandOrange.opacity(0.08))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.brandOrange.opacity(0.2), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var addGoalRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "target").font(.subheadline).foregroundColor(Color.tertiaryText)
            TextField("Add a new goal...", text: $newGoalText)
                .font(.subheadline).submitLabel(.done).onSubmit { addGoal() }
            Button(action: addGoal) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundColor(newGoalText.isEmpty ? Color.tertiaryText : Color.brandBlue)
            }
            .disabled(newGoalText.isEmpty)
        }
        .padding(14)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }

    private var crushedBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark").font(.caption.bold()).foregroundColor(Color.brandGreen)
            Text("\(completed) goal\(completed == 1 ? "" : "s") crushed today 🎯")
                .font(.subheadline.bold()).foregroundColor(Color.brandGreen)
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .background(Color.brandGreen.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func addGoal() {
        let trimmed = newGoalText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        context.insert(GoalModel(title: trimmed, order: todayGoals.count))
        newGoalText = ""
    }
}

// MARK: - Goal Row

struct GoalRow: View {
    @Bindable var goal: GoalModel
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button {
                withAnimation(.spring(response: 0.3)) { goal.isCompleted.toggle() }
            } label: {
                ZStack {
                    Circle()
                        .fill(goal.isCompleted ? Color.brandGreen : Color.clear)
                        .frame(width: 28, height: 28)
                    Circle()
                        .stroke(goal.isCompleted ? Color.brandGreen : Color(UIColor.separator), lineWidth: 2)
                        .frame(width: 28, height: 28)
                    if goal.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .buttonStyle(.plain)

            Text(goal.title)
                .font(.subheadline)
                .foregroundColor(goal.isCompleted ? Color.secondaryText : Color.primaryText)
                .strikethrough(goal.isCompleted, color: Color.secondaryText)

            Spacer()

            Button { withAnimation { goal.isTopPriority.toggle() } } label: {
                Image(systemName: goal.isTopPriority ? "star.fill" : "star")
                    .font(.subheadline)
                    .foregroundColor(goal.isTopPriority ? Color.brandOrange : Color.tertiaryText)
            }
            .buttonStyle(.plain)

            Button(action: onDelete) {
                Image(systemName: "xmark").font(.caption.bold()).foregroundColor(Color.tertiaryText)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}
