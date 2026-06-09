// SupportingViews.swift
// WorkoutCalendar

import SwiftUI

// MARK: - SavingView

struct SavingView: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView().scaleEffect(1.5)
            Text("Adding events to Calendar…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Saving")
        .navigationBarBackButtonHidden()
    }
}

// MARK: - SuccessView

struct SuccessView: View {
    @EnvironmentObject var vm: WorkoutViewModel
    let created: Int
    let skipped: Int

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.green)

            VStack(spacing: 8) {
                Text("Done!")
                    .font(.largeTitle.bold())

                Text("\(created) event\(created == 1 ? "" : "s") added to your \(vm.calendarName) calendar.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                if skipped > 0 {
                    Text("\(skipped) duplicate\(skipped == 1 ? "" : "s") skipped.")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            .padding(.horizontal, 32)

            if !vm.parseWarnings.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Notes").font(.caption.bold()).foregroundStyle(.secondary)
                    ForEach(vm.parseWarnings, id: \.self) { w in
                        Text("• \(w)").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.horizontal)
            }

            Spacer()

            VStack(spacing: 12) {
                Button(action: vm.reset) {
                    Text("Start Over")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Button(action: vm.backToPreview) {
                    Text("Back to Preview")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .navigationTitle("")
        .navigationBarBackButtonHidden()
    }
}

// MARK: - PermissionDeniedView

struct PermissionDeniedView: View {
    @EnvironmentObject var vm: WorkoutViewModel

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 64))
                .foregroundStyle(.red)

            VStack(spacing: 8) {
                Text("Calendar Access Denied")
                    .font(.title2.bold())

                Text("This app needs access to your calendars.\n\nGo to Settings → Privacy & Security → Calendars and enable access.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()

            VStack(spacing: 12) {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Label("Open Settings", systemImage: "gear")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Button(action: vm.goBack) {
                    Text("Go Back")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .navigationTitle("Permission Required")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
    }
}

// MARK: - ErrorView

struct ErrorView: View {
    @EnvironmentObject var vm: WorkoutViewModel
    let message: String

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.red)

            VStack(spacing: 8) {
                Text("Something went wrong")
                    .font(.title2.bold())

                Text(message)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()

            Button(action: vm.goBack) {
                Text("Go Back & Edit")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .navigationTitle("Error")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
    }
}
