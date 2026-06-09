// ContentView.swift
// WorkoutCalendar
//
// Root router — switches between screens based on viewModel.screen.

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: WorkoutViewModel

    var body: some View {
        NavigationStack {
            Group {
                switch vm.screen {
                case .input:
                    WorkoutInputView()

                case .preview:
                    PreviewView()

                case .saving:
                    SavingView()

                case .success(let created, let skipped):
                    SuccessView(created: created, skipped: skipped)

                case .permissionDenied:
                    PermissionDeniedView()

                case .error(let msg):
                    ErrorView(message: msg)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: vm.screen)
        }
    }
}
