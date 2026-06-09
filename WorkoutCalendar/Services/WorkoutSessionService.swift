// WorkoutSessionService.swift
// WorkoutCalendar
//
// Manages a live HKWorkoutBuilder session.
// Start → tracks elapsed time + calories burned → End → saves to Health.

import HealthKit
import Foundation
import Combine

@MainActor
final class WorkoutSessionService: ObservableObject {

    private let store = HKHealthStore()
    private var builder: HKWorkoutBuilder?
    private var timer:   Timer?

    @Published var isActive:         Bool   = false
    @Published var elapsedSeconds:   Int    = 0
    @Published var caloriesBurned:   Int    = 0
    @Published var justFinished:     Bool   = false

    var elapsedDisplay: String {
        let h = elapsedSeconds / 3600
        let m = (elapsedSeconds % 3600) / 60
        let s = elapsedSeconds % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%02d:%02d", m, s)
    }

    // MARK: - Start

    func startWorkout(activityType: HKWorkoutActivityType = .traditionalStrengthTraining) async {
        guard HKHealthStore.isHealthDataAvailable() else { return }

        // Request write permission for workouts + active energy
        let writeTypes: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            HKQuantityType(.activeEnergyBurned)
        ]
        do {
            try await store.requestAuthorization(toShare: writeTypes, read: [])
        } catch { return }

        let config = HKWorkoutConfiguration()
        config.activityType = activityType
        config.locationType = .indoor

        let newBuilder = HKWorkoutBuilder(healthStore: store,
                                          configuration: config,
                                          device: .local())
        self.builder = newBuilder

        do {
            try await newBuilder.beginCollection(at: Date())
            isActive       = true
            elapsedSeconds = 0
            caloriesBurned = 0
            justFinished   = false

            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                guard let self else { return }
                Task { @MainActor in
                    self.elapsedSeconds += 1
                    // Estimate ~5 kcal/min for strength training
                    self.caloriesBurned = self.elapsedSeconds * 5 / 60
                }
            }
        } catch { }
    }

    // MARK: - End

    func endWorkout() async {
        timer?.invalidate()
        timer = nil
        isActive = false

        guard let builder else { return }

        do {
            // Add estimated active energy sample
            if caloriesBurned > 0,
               let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) {
                let qty    = HKQuantity(unit: .kilocalorie(), doubleValue: Double(caloriesBurned))
                let sample = HKQuantitySample(type: energyType, quantity: qty,
                                              start: Date().addingTimeInterval(-Double(elapsedSeconds)),
                                              end: Date())
                try await builder.addSamples([sample])
            }

            try await builder.endCollection(at: Date())
            _ = try await builder.finishWorkout()
            justFinished = true
        } catch { }

        self.builder = nil
    }

    // MARK: - Discard

    func discardWorkout() {
        timer?.invalidate()
        timer    = nil
        isActive = false
        builder?.discardWorkout()
        builder  = nil
        elapsedSeconds = 0
        caloriesBurned = 0
    }
}
