// WorkoutInputView.swift
// WorkoutCalendar

import SwiftUI

struct WorkoutInputView: View {
    @EnvironmentObject var vm: WorkoutViewModel
    @FocusState private var editorFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerSection
                pasteSection

                if !vm.parseWarnings.isEmpty {
                    warningsSection
                }

                configSection
                generateButton
            }
            .padding()
        }
        .navigationTitle("Workout → Calendar")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { editorFocused = false }
            }
        }
    }

    private var headerSection: some View {
        Text("Paste your workout note, configure the schedule, then tap Generate.")
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }

    private var pasteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Workout Note", systemImage: "note.text")
                .font(.headline)

            ZStack(alignment: .topLeading) {
                TextEditor(text: $vm.workoutText)
                    .focused($editorFocused)
                    .frame(minHeight: 200)
                    .font(.system(.body, design: .monospaced))
                    .padding(8)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(.separator), lineWidth: 0.5)
                    )

                if vm.workoutText.isEmpty {
                    Text("e.g.\nWORKOUT SPLIT\nDay 1: Lower Body A\nDay 2: Upper Body\n\nEXERCISES\nDay 1 — Lower Body A (Glute Focus):\n- Hip Thrusts | 3x15\n- RDL | 3x12")
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(.tertiary)
                        .padding(16)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private var warningsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Warnings from last parse", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.orange)
            ForEach(vm.parseWarnings, id: \.self) { w in
                Text("• \(w)").font(.caption).foregroundStyle(.orange)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var configSection: some View {
        VStack(spacing: 0) {
            FormRow(label: "Day 1 starts on") {
                Picker("Day 1", selection: $vm.startWeekday) {
                    ForEach(Weekday.allCases) { wd in
                        Text(wd.name).tag(wd)
                    }
                }
                .pickerStyle(.menu)
            }

            Divider().padding(.leading)

            FormRow(label: "First event date") {
                DatePicker("", selection: $vm.startDate, displayedComponents: .date)
                    .labelsHidden()
            }

            Divider().padding(.leading)

            FormRow(label: "Start time") {
                TimePicker(hour: $vm.startHour, minute: $vm.startMinute)
            }

            Divider().padding(.leading)

            FormRow(label: "End time") {
                TimePicker(hour: $vm.endHour, minute: $vm.endMinute)
            }

            Divider().padding(.leading)

            FormRow(label: "Calendar") {
                Text(vm.calendarName).foregroundStyle(.secondary)
            }
        }
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var generateButton: some View {
        Button(action: vm.parseWorkout) {
            Label("Preview Events", systemImage: "calendar.badge.plus")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(vm.workoutText.isEmpty ? Color.accentColor.opacity(0.4) : Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(vm.workoutText.isEmpty)
    }
}

// MARK: - Helpers

private struct FormRow<Content: View>: View {
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack {
            Text(label).font(.subheadline)
            Spacer()
            content()
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }
}

private struct TimePicker: View {
    @Binding var hour: Int
    @Binding var minute: Int

    private let hours   = Array(0...23)
    private let minutes = [0, 15, 30, 45]

    var body: some View {
        HStack(spacing: 2) {
            Picker("Hour", selection: $hour) {
                ForEach(hours, id: \.self) { h in
                    Text(hourLabel(h)).tag(h)
                }
            }
            .pickerStyle(.menu)
            .frame(width: 90)

            Text(":").foregroundStyle(.secondary)

            Picker("Minute", selection: $minute) {
                ForEach(minutes, id: \.self) { m in
                    Text(String(format: "%02d", m)).tag(m)
                }
            }
            .pickerStyle(.menu)
            .frame(width: 60)
        }
    }

    private func hourLabel(_ h: Int) -> String {
        let period = h < 12 ? "AM" : "PM"
        let h12    = h == 0 ? 12 : (h > 12 ? h - 12 : h)
        return "\(h12) \(period)"
    }
}
