// PreviewView.swift
// WorkoutCalendar

import SwiftUI

struct PreviewView: View {
    @EnvironmentObject var vm: WorkoutViewModel

    var body: some View {
        VStack(spacing: 0) {
            summaryBar

            List {
                if !vm.parseWarnings.isEmpty {
                    Section("Warnings") {
                        ForEach(vm.parseWarnings, id: \.self) { w in
                            Label(w, systemImage: "exclamationmark.triangle.fill")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                }

                Section("Events to create") {
                    ForEach(vm.parsedDays) { day in
                        WorkoutDayRow(day: day)
                    }
                }
            }
            .listStyle(.insetGrouped)

            actionBar
        }
        .navigationTitle("Preview")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: vm.goBack) {
                    Label("Edit", systemImage: "chevron.left")
                }
            }
        }
    }

    private var summaryBar: some View {
        HStack {
            Image(systemName: "calendar")
                .foregroundStyle(.tint)
            Text(vm.previewSummary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemBackground))
    }

    private var actionBar: some View {
        VStack(spacing: 12) {
            Button {
                Task { await vm.saveToCalendar() }
            } label: {
                Label("Add to \(vm.calendarName) Calendar", systemImage: "calendar.badge.checkmark")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }

            Button(role: .cancel, action: vm.goBack) {
                Text("Back to Edit")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground).shadow(.drop(radius: 4, y: -2)))
    }
}

// MARK: - WorkoutDayRow

struct WorkoutDayRow: View {
    let day: WorkoutDay
    @State private var expanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $expanded) {
            ForEach(day.exercises) { ex in
                HStack(alignment: .top, spacing: 8) {
                    Text("•").foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ex.name).font(.subheadline)
                        if let sr = ex.setsReps {
                            Text(sr).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.vertical, 2)
            }

            if day.exercises.isEmpty {
                Text("No exercises parsed")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .italic()
            }
        } label: {
            HStack {
                Text(String(day.weekday.name.prefix(3)))
                    .font(.caption.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.accentColor.opacity(0.15))
                    .foregroundStyle(.tint)
                    .clipShape(Capsule())

                VStack(alignment: .leading, spacing: 2) {
                    Text(day.splitName).font(.subheadline.bold())
                    Text(day.timeRangeDisplay).font(.caption).foregroundStyle(.secondary)
                }

                Spacer()

                Text("\(day.exercises.count) ex")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
