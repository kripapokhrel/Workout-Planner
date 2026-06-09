// EditWorkoutDaySheet.swift
// WorkoutCalendar

import SwiftUI
import SwiftData

struct EditWorkoutDaySheet: View {
    @Bindable var workout: WorkoutDayModel
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss)      private var dismiss

    @State private var newExerciseName   = ""
    @State private var newExerciseSets   = ""
    @State private var showDeleteConfirm = false

    private let weekdays = Weekday.allCases

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        splitNameSection
                        scheduleSection
                        exercisesSection
                        addExerciseSection
                        deleteSection
                        Spacer(minLength: 24)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Edit Day \(workout.dayNumber)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .font(.subheadline.bold())
                }
            }
            .confirmationDialog("Delete this workout day?", isPresented: $showDeleteConfirm,
                                titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    context.delete(workout)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    // MARK: - Split Name

    private var splitNameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Workout Name", systemImage: "pencil")
                .font(.system(size: 15, weight: .semibold)).foregroundColor(Color.primaryText)

            TextField("e.g. Lower Body A", text: $workout.splitName)
                .font(.system(size: 17, weight: .medium))
                .padding(14)
                .background(Color.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
        }
    }

    // MARK: - Schedule

    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Schedule", systemImage: "calendar")
                .font(.system(size: 15, weight: .semibold)).foregroundColor(Color.primaryText)

            VStack(spacing: 0) {
                // Weekday
                HStack {
                    Text("Day of week").font(.subheadline).foregroundColor(Color.primaryText)
                    Spacer()
                    Picker("", selection: $workout.weekdayRaw) {
                        ForEach(Weekday.allCases, id: \.rawValue) { wd in
                            Text(wd.name).tag(wd.rawValue)
                        }
                    }.pickerStyle(.menu)
                }
                .padding(.horizontal, 16).padding(.vertical, 13)

                Divider().padding(.leading, 16)

                // Start time
                HStack {
                    Text("Start time").font(.subheadline).foregroundColor(Color.primaryText)
                    Spacer()
                    Picker("Hour", selection: $workout.startHour) {
                        ForEach(0...23, id: \.self) { h in Text(hourLabel(h)).tag(h) }
                    }.pickerStyle(.menu).frame(width: 90)
                    Text(":").foregroundColor(Color.secondaryText)
                    Picker("Min", selection: $workout.startMinute) {
                        ForEach([0, 15, 30, 45], id: \.self) { m in
                            Text(String(format: "%02d", m)).tag(m)
                        }
                    }.pickerStyle(.menu).frame(width: 60)
                }
                .padding(.horizontal, 16).padding(.vertical, 13)

                Divider().padding(.leading, 16)

                // End time
                HStack {
                    Text("End time").font(.subheadline).foregroundColor(Color.primaryText)
                    Spacer()
                    Picker("Hour", selection: $workout.endHour) {
                        ForEach(0...23, id: \.self) { h in Text(hourLabel(h)).tag(h) }
                    }.pickerStyle(.menu).frame(width: 90)
                    Text(":").foregroundColor(Color.secondaryText)
                    Picker("Min", selection: $workout.endMinute) {
                        ForEach([0, 15, 30, 45], id: \.self) { m in
                            Text(String(format: "%02d", m)).tag(m)
                        }
                    }.pickerStyle(.menu).frame(width: 60)
                }
                .padding(.horizontal, 16).padding(.vertical, 13)
            }
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
        }
    }

    // MARK: - Exercises List

    private var exercisesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Exercises", systemImage: "figure.strengthtraining.traditional")
                    .font(.system(size: 15, weight: .semibold)).foregroundColor(Color.primaryText)
                Spacer()
                Text("\(workout.exercises.count) exercises")
                    .font(.caption).foregroundColor(Color.secondaryText)
            }

            if workout.exercises.isEmpty {
                Text("No exercises yet. Add some below.")
                    .font(.caption).foregroundColor(Color.tertiaryText)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 0) {
                    ForEach(workout.exercises.sorted(by: { $0.order < $1.order })) { ex in
                        ExerciseEditRow(exercise: ex) {
                            context.delete(ex)
                            workout.exercises.removeAll { $0.id == ex.id }
                        }
                        if ex.id != workout.exercises.sorted(by: { $0.order < $1.order }).last?.id {
                            Divider().padding(.leading, 16)
                        }
                    }
                }
                .background(Color.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
            }
        }
    }

    // MARK: - Add Exercise

    private var addExerciseSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Add Exercise", systemImage: "plus.circle")
                .font(.system(size: 15, weight: .semibold)).foregroundColor(Color.primaryText)

            VStack(spacing: 10) {
                TextField("Exercise name (e.g. Hip Thrusts)", text: $newExerciseName)
                    .padding(12)
                    .background(Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .shadow(color: .black.opacity(0.03), radius: 4, x: 0, y: 2)

                HStack(spacing: 10) {
                    TextField("Sets × Reps (e.g. 3x15)", text: $newExerciseSets)
                        .padding(12)
                        .background(Color.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .shadow(color: .black.opacity(0.03), radius: 4, x: 0, y: 2)

                    Button(action: addExercise) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(newExerciseName.isEmpty ? Color.tertiaryText : Color.brandBlue)
                    }
                    .disabled(newExerciseName.isEmpty)
                }
            }
        }
    }

    // MARK: - Delete Day

    private var deleteSection: some View {
        Button(role: .destructive) {
            showDeleteConfirm = true
        } label: {
            Label("Delete This Workout Day", systemImage: "trash")
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity).padding()
                .background(Color.red.opacity(0.08))
                .foregroundColor(.red)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Actions

    private func addExercise() {
        let name = newExerciseName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        let sets = newExerciseSets.trimmingCharacters(in: .whitespaces)
        let order = (workout.exercises.map { $0.order }.max() ?? -1) + 1
        let ex = ExerciseModel(name: name, setsReps: sets.isEmpty ? nil : sets, order: order)
        context.insert(ex)
        workout.exercises.append(ex)
        newExerciseName = ""
        newExerciseSets = ""
    }

    private func hourLabel(_ h: Int) -> String {
        let p  = h < 12 ? "AM" : "PM"
        let h2 = h == 0 ? 12 : (h > 12 ? h - 12 : h)
        return "\(h2) \(p)"
    }
}

// MARK: - Exercise Edit Row

struct ExerciseEditRow: View {
    @Bindable var exercise: ExerciseModel
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "line.3.horizontal")
                .font(.caption).foregroundColor(Color.tertiaryText)

            VStack(alignment: .leading, spacing: 2) {
                TextField("Exercise name", text: $exercise.name)
                    .font(.subheadline.bold()).foregroundColor(Color.primaryText)
                TextField("Sets (e.g. 3x15)", text: Binding(
                    get:  { exercise.setsReps ?? "" },
                    set:  { exercise.setsReps = $0.isEmpty ? nil : $0 }
                ))
                .font(.caption).foregroundColor(Color.secondaryText)
            }

            Spacer()

            Button(action: onDelete) {
                Image(systemName: "minus.circle.fill")
                    .font(.title3).foregroundColor(.red.opacity(0.8))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}
