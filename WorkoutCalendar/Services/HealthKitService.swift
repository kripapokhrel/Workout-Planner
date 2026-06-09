// HealthKitService.swift
// WorkoutCalendar

import HealthKit
import Foundation
import Combine

@MainActor
final class HealthKitService: ObservableObject {

    private let store = HKHealthStore()

    @Published var isAuthorized:   Bool   = false
    @Published var steps:          Int    = 0
    @Published var activeCalories: Int    = 0
    @Published var sleepHours:     Double = 0
    @Published var restingHR:      Int    = 0

    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private var readTypes: Set<HKObjectType> {
        var types = Set<HKObjectType>()
        if let t = HKObjectType.quantityType(forIdentifier: .stepCount)          { types.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) { types.insert(t) }
        if let t = HKObjectType.quantityType(forIdentifier: .restingHeartRate)   { types.insert(t) }
        if let t = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)      { types.insert(t) }
        return types
    }

    // MARK: - Permission

    func requestPermission() async {
        guard Self.isAvailable else { return }
        do {
            try await store.requestAuthorization(toShare: [], read: readTypes)
            isAuthorized = true
            await fetchAll()
        } catch {
            isAuthorized = false
        }
    }

    // MARK: - Fetch all

    func fetchAll() async {
        async let s  = fetchSteps()
        async let c  = fetchActiveCalories()
        async let sl = fetchSleep()
        async let hr = fetchRestingHR()
        steps          = await s
        activeCalories = await c
        sleepHours     = await sl
        restingHR      = await hr
    }

    // MARK: - Steps

    private func fetchSteps() async -> Int {
        guard let type = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return 0 }
        return await fetchSum(type: type, unit: .count())
    }

    // MARK: - Active Calories

    private func fetchActiveCalories() async -> Int {
        guard let type = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return 0 }
        return await fetchSum(type: type, unit: .kilocalorie())
    }

    // MARK: - Sleep

    private func fetchSleep() async -> Double {
        guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return 0 }
        let cal   = Calendar.current
        let start = cal.date(byAdding: .hour, value: -16, to: cal.startOfDay(for: Date()))!
        let end   = Date()

        return await withCheckedContinuation { cont in
            let pred  = HKQuery.predicateForSamples(withStart: start, end: end)
            let query = HKSampleQuery(sampleType: type, predicate: pred,
                                      limit: HKObjectQueryNoLimit,
                                      sortDescriptors: nil) { _, samples, _ in
                let asleepValues: Set<Int> = [
                    HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
                    HKCategoryValueSleepAnalysis.asleepCore.rawValue,
                    HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
                    HKCategoryValueSleepAnalysis.asleepREM.rawValue
                ]
                let total = (samples as? [HKCategorySample])?
                    .filter { asleepValues.contains($0.value) }
                    .reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) } ?? 0
                cont.resume(returning: total / 3600)
            }
            self.store.execute(query)
        }
    }

    // MARK: - Resting Heart Rate

    private func fetchRestingHR() async -> Int {
        guard let type = HKQuantityType.quantityType(forIdentifier: .restingHeartRate) else { return 0 }
        let (start, end) = todayRange()
        return await withCheckedContinuation { cont in
            let pred  = HKQuery.predicateForSamples(withStart: start, end: end)
            let query = HKStatisticsQuery(quantityType: type,
                                          quantitySamplePredicate: pred,
                                          options: .discreteAverage) { _, stats, _ in
                let val = stats?.averageQuantity()?.doubleValue(for: HKUnit(from: "count/min")) ?? 0
                cont.resume(returning: Int(val))
            }
            store.execute(query)
        }
    }

    // MARK: - Helpers

    private func fetchSum(type: HKQuantityType, unit: HKUnit) async -> Int {
        let (start, end) = todayRange()
        return await withCheckedContinuation { cont in
            let pred  = HKQuery.predicateForSamples(withStart: start, end: end)
            let query = HKStatisticsQuery(quantityType: type,
                                          quantitySamplePredicate: pred,
                                          options: .cumulativeSum) { _, stats, _ in
                let val = stats?.sumQuantity()?.doubleValue(for: unit) ?? 0
                cont.resume(returning: Int(val))
            }
            store.execute(query)
        }
    }

    private func todayRange() -> (Date, Date) {
        let cal   = Calendar.current
        return (cal.startOfDay(for: Date()), Date())
    }
}
