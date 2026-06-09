// WorkoutsView.swift
// WorkoutCalendar

import SwiftUI
import SwiftData

struct WorkoutsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \WorkoutDayModel.dayNumber) private var workouts: [WorkoutDayModel]

    @State private var showImportSheet = false
    @State private var expandedDay: PersistentIdentifier? = nil
    @State private var isReordering = false

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            if isReordering {
                reorderView
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Workout Plan")
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundColor(Color.primaryText)
                                Text("Weekly split · Tap a day to expand")
                                    .font(.subheadline)
                                    .foregroundColor(Color.secondaryText)
                            }
                            Spacer()
                            if !workouts.isEmpty {
                                Button {
                                    withAnimation { isReordering = true }
                                } label: {
                                    Label("Reorder", systemImage: "arrow.up.arrow.down")
                                        .font(.caption.bold())
                                        .padding(.horizontal, 12).padding(.vertical, 6)
                                        .background(Color.brandBlue.opacity(0.1))
                                        .foregroundColor(Color.brandBlue)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                        if workouts.isEmpty {
                            emptyState
                        } else {
                            ForEach(workouts) { workout in
                                WorkoutDayCard(
                                    workout: workout,
                                    isExpanded: expandedDay == workout.id
                                ) {
                                    withAnimation(.spring(response: 0.35)) {
                                        expandedDay = (expandedDay == workout.id) ? nil : workout.id
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        Spacer(minLength: 80)
                    }
                    .padding(.top, 8)
                }

                // FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button { showImportSheet = true } label: {
                            Image(systemName: "square.and.arrow.down")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(Color.brandBlue)
                                .clipShape(Circle())
                                .shadow(color: Color.brandBlue.opacity(0.4), radius: 10, x: 0, y: 5)
                        }
                        .padding(.trailing, 24)
                        .padding(.bottom, 16)
                    }
                }
            }
        }
        .sheet(isPresented: $showImportSheet) { ImportWorkoutSheet() }
    }

    // MARK: - Reorder View

    private var reorderView: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                List {
                    ForEach(workouts) { workout in
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(workout.splitName)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color.primaryText)
                                Text(workout.weekday.name)
                                    .font(.caption)
                                    .foregroundColor(Color.secondaryText)
                            }
                            Spacer()
                            Text("Day \(workout.dayNumber)")
                                .font(.caption.bold())
                                .foregroundColor(Color.secondaryText)
                        }
                        .padding(.vertical, 4)
                    }
                    .onMove(perform: moveDays)
                }
                .listStyle(.plain)
                .environment(\.editMode, .constant(.active))
            }
            .navigationTitle("Reorder Days")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        withAnimation { isReordering = false }
                    }
                    .font(.subheadline.bold())
                }
            }
        }
    }

    private func moveDays(from source: IndexSet, to destination: Int) {
        var ordered = workouts.sorted { $0.dayNumber < $1.dayNumber }
        ordered.move(fromOffsets: source, toOffset: destination)
        for (newIndex, workout) in ordered.enumerated() {
            workout.dayNumber = newIndex + 1
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 48))
                .foregroundColor(Color.brandBlue.opacity(0.4))
            Text("No workouts yet")
                .font(.headline)
                .foregroundColor(Color.primaryText)
            Text("Tap the import button to load your workout split from Apple Notes.")
                .font(.subheadline)
                .foregroundColor(Color.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button { showImportSheet = true } label: {
                Label("Import from Notes", systemImage: "square.and.arrow.down")
                    .font(.subheadline.bold())
                    .padding(.horizontal, 20).padding(.vertical, 10)
                    .background(Color.brandBlue)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

// MARK: - Workout Day Card

struct WorkoutDayCard: View {
    @Environment(\.modelContext) private var context
    let workout:    WorkoutDayModel
    let isExpanded: Bool
    let onTap:      () -> Void
    @State private var showEdit = false

    private var badgeColor: Color {
        let colors: [Color] = [.brandBlue, .brandGreen, .brandOrange, .brandPurple, .brandTeal]
        return colors[(workout.dayNumber - 1) % colors.count]
    }

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onTap) {
                HStack(spacing: 14) {
                    IconBadge(systemName: "figure.strengthtraining.traditional", color: badgeColor)

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text("\(workout.weekday.name.prefix(3)) — \(workout.splitName)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color.primaryText)
                            if workout.isToday {
                                Text("Today")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 8).padding(.vertical, 3)
                                    .background(Color.brandBlue)
                                    .foregroundColor(.white)
                                    .clipShape(Capsule())
                            }
                        }
                        HStack(spacing: 4) {
                            Image(systemName: "clock").font(.caption2)
                            Text(workout.timeDisplay).font(.caption)
                            if workout.totalCount > 0 {
                                Text("· \(workout.completedCount)/\(workout.totalCount) done").font(.caption)
                            }
                        }
                        .foregroundColor(Color.secondaryText)
                    }

                    Spacer()

                    HStack(spacing: 12) {
                        // Edit button
                        Button {
                            showEdit = true
                        } label: {
                            Image(systemName: "pencil.circle")
                                .font(.system(size: 20))
                                .foregroundColor(Color.secondaryText)
                        }
                        .buttonStyle(.plain)

                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption.bold())
                            .foregroundColor(Color.secondaryText)
                    }
                }
                .padding(16)
            }
            .buttonStyle(.plain)
            .sheet(isPresented: $showEdit) { EditWorkoutDaySheet(workout: workout) }

            if workout.totalCount > 0 {
                AppProgressBar(value: workout.progress, color: badgeColor)
                    .padding(.horizontal, 16)
                    .padding(.bottom, isExpanded ? 0 : 12)
            }

            if isExpanded {
                Divider().padding(.horizontal, 16)
                VStack(spacing: 0) {
                    ForEach(workout.exercises.sorted(by: { $0.order < $1.order })) { exercise in
                        ExerciseRow(exercise: exercise)
                        if exercise.id != workout.exercises.last?.id {
                            Divider().padding(.leading, 52)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Exercise Row

struct ExerciseRow: View {
    @Bindable var exercise: ExerciseModel

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3)) { exercise.isCompleted.toggle() }
            } label: {
                ZStack {
                    Circle()
                        .fill(exercise.isCompleted ? Color.brandBlue : Color.clear)
                        .frame(width: 28, height: 28)
                    Circle()
                        .stroke(exercise.isCompleted ? Color.brandBlue : Color(UIColor.separator), lineWidth: 2)
                        .frame(width: 28, height: 28)
                    if exercise.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .buttonStyle(.plain)

            Text(exercise.name)
                .font(.subheadline)
                .foregroundColor(exercise.isCompleted ? Color.secondaryText : Color.primaryText)
                .strikethrough(exercise.isCompleted, color: Color.secondaryText)

            Spacer()

            if let sr = exercise.setsFormatted {
                Text(sr).font(.subheadline).foregroundColor(Color.secondaryText)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}

// MARK: - Import Sheet

struct ImportWorkoutSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss)      private var dismiss

    @State private var noteText     = ""
    @State private var startWeekday: Weekday = .monday
    @State private var startHour    = 14
    @State private var endHour      = 15
    @State private var parsedDays:  [WorkoutDay] = []
    @State private var showPreview  = false
    @State private var warnings:    [String] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Paste your Apple Note text below to import your workout split.")
                        .font(.subheadline)
                        .foregroundColor(Color.secondaryText)

                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $noteText)
                            .frame(minHeight: 180)
                            .font(.system(.body, design: .monospaced))
                            .padding(10)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        if noteText.isEmpty {
                            Text("WORKOUT SPLIT\nDay 1: Lower Body A\n\nEXERCISES\nDay 1 — Lower Body A:\n- Hip Thrusts | 3x15")
                                .font(.system(.caption, design: .monospaced))
                                .foregroundColor(Color.tertiaryText)
                                .padding(18)
                                .allowsHitTesting(false)
                        }
                    }

                    VStack(spacing: 0) {
                        configRow("Day 1 starts on") {
                            Picker("", selection: $startWeekday) {
                                ForEach(Weekday.allCases) { wd in Text(wd.name).tag(wd) }
                            }.pickerStyle(.menu)
                        }
                        Divider().padding(.leading)
                        configRow("Start hour") {
                            Picker("", selection: $startHour) {
                                ForEach(0...23, id: \.self) { h in Text(hourLabel(h)).tag(h) }
                            }.pickerStyle(.menu)
                        }
                        Divider().padding(.leading)
                        configRow("End hour") {
                            Picker("", selection: $endHour) {
                                ForEach(0...23, id: \.self) { h in Text(hourLabel(h)).tag(h) }
                            }.pickerStyle(.menu)
                        }
                    }
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    if !warnings.isEmpty {
                        ForEach(warnings, id: \.self) { w in
                            Label(w, systemImage: "exclamationmark.triangle.fill")
                                .font(.caption).foregroundColor(.orange)
                        }
                    }

                    Button(action: parseNote) {
                        Text(showPreview ? "Re-parse" : "Parse Workout")
                            .font(.headline).frame(maxWidth: .infinity).padding()
                            .background(noteText.isEmpty ? Color.brandBlue.opacity(0.4) : Color.brandBlue)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(noteText.isEmpty)

                    if showPreview && !parsedDays.isEmpty { previewSection }
                }
                .padding(20)
            }
            .navigationTitle("Import Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Preview — \(parsedDays.count) days")
                .font(.headline).foregroundColor(Color.primaryText)

            ForEach(parsedDays, id: \.id) { day in
                HStack {
                    Text(String(day.weekday.name.prefix(3)))
                        .font(.caption.bold())
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Color.brandBlue.opacity(0.12))
                        .foregroundColor(Color.brandBlue)
                        .clipShape(Capsule())
                    Text(day.splitName).font(.subheadline.bold())
                    Spacer()
                    Text("\(day.exercises.count) exercises").font(.caption).foregroundColor(Color.secondaryText)
                }
                .padding(12)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            Button(action: saveWorkouts) {
                Label("Save to Workouts", systemImage: "checkmark.circle.fill")
                    .font(.headline).frame(maxWidth: .infinity).padding()
                    .background(Color.brandGreen).foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    @ViewBuilder
    private func configRow<C: View>(_ label: String, @ViewBuilder content: () -> C) -> some View {
        HStack {
            Text(label).font(.subheadline)
            Spacer()
            content()
        }
        .padding(.horizontal).padding(.vertical, 12)
    }

    private func hourLabel(_ h: Int) -> String {
        let p = h < 12 ? "AM" : "PM"
        let h2 = h == 0 ? 12 : (h > 12 ? h - 12 : h)
        return "\(h2) \(p)"
    }

    private func parseNote() {
        let result = WorkoutParser.parse(text: noteText, startWeekday: startWeekday,
                                         startHour: startHour, startMinute: 0,
                                         endHour: endHour, endMinute: 0)
        parsedDays  = result.days
        warnings    = result.warnings + result.errors
        showPreview = result.isValid
    }

    private func saveWorkouts() {
        for (idx, day) in parsedDays.enumerated() {
            let model = WorkoutDayModel(
                dayNumber: day.dayNumber, splitName: day.splitName,
                weekdayRaw: day.weekday.rawValue,
                startHour: day.startHour, startMinute: day.startMinute,
                endHour: day.endHour, endMinute: day.endMinute,
                colorHex: WorkoutDayModel.badgeColors[idx % WorkoutDayModel.badgeColors.count]
            )
            context.insert(model)
            for (order, ex) in day.exercises.enumerated() {
                let exModel = ExerciseModel(name: ex.name, setsReps: ex.setsReps, order: order)
                model.exercises.append(exModel)
                context.insert(exModel)
            }
        }
        dismiss()
    }
}
