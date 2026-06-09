// MealsView.swift
// WorkoutCalendar

import SwiftUI
import SwiftData

struct MealsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \MealItemModel.order) private var allMeals: [MealItemModel]
    @Query private var profiles: [UserProfile]

    @State private var showAddSheet    = false
    @State private var addingMealType: MealType = .breakfast

    private var profile: UserProfile? { profiles.first }
    private var calorieGoal: Int { profile?.caloricGoal ?? 2000 }

    private var todayMeals: [MealItemModel] { allMeals.filter { Calendar.current.isDateInToday($0.date) } }
    private func meals(for type: MealType) -> [MealItemModel] { todayMeals.filter { $0.mealType == type } }

    private var totalCalories: Int    { todayMeals.reduce(0) { $0 + $1.calories } }
    private var totalProtein:  Double { todayMeals.reduce(0) { $0 + $1.protein } }
    private var totalCarbs:    Double { todayMeals.reduce(0) { $0 + $1.carbs } }
    private var totalFat:      Double { todayMeals.reduce(0) { $0 + $1.fat } }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Meal Planner")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(Color.primaryText)
                        Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()))
                            .font(.subheadline)
                            .foregroundColor(Color.secondaryText)
                    }

                    dailySummaryCard
                    ForEach(MealType.allCases, id: \.self) { type in
                        MealSection(type: type, items: meals(for: type),
                                    suggestions: MealSuggestions.daily(for: type)) {
                            addingMealType = type; showAddSheet = true
                        } onDelete: { context.delete($0) } onAddSuggestion: { s in
                            context.insert(MealItemModel(
                                mealType: type, name: s.name,
                                protein: s.protein, carbs: s.carbs, fat: s.fat,
                                tag: s.tag))
                        }
                    }
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
        }
        .sheet(isPresented: $showAddSheet) { AddMealSheet(mealType: addingMealType) }
    }

    private var dailySummaryCard: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Daily Summary")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color.primaryText)
                Spacer()
                Text("Goal: \(calorieGoal) kcal")
                    .font(.caption)
                    .foregroundColor(Color.secondaryText)
            }

            HStack(spacing: 0) {
                MacroStat(icon: "flame.fill",             color: Color.brandOrange,
                          value: "\(totalCalories)",       label: "Calories")
                Divider().frame(height: 40)
                MacroStat(icon: "circle.hexagongrid.fill", color: Color.brandTeal,
                          value: "\(Int(totalProtein))g",  label: "Protein")
                Divider().frame(height: 40)
                MacroStat(icon: "leaf.fill",              color: Color.brandGreen,
                          value: "\(Int(totalCarbs))g",    label: "Carbs")
                Divider().frame(height: 40)
                MacroStat(icon: "drop.fill",              color: Color.brandPurple,
                          value: "\(Int(totalFat))g",      label: "Fat")
            }

            AppProgressBar(value: min(Double(totalCalories) / Double(calorieGoal), 1.0),
                           color: Color.brandOrange, height: 6)

            // Remaining
            let remaining = calorieGoal - totalCalories
            HStack {
                Text(remaining >= 0 ? "\(remaining) kcal remaining" : "\(abs(remaining)) kcal over goal")
                    .font(.caption.bold())
                    .foregroundColor(remaining >= 0 ? Color.brandGreen : Color.brandOrange)
                Spacer()
                Text("Calories = protein×4 + carbs×4 + fat×9")
                    .font(.caption2)
                    .foregroundColor(Color.tertiaryText)
            }
        }
        .cardStyle()
    }
}

// MARK: - Macro Stat

private struct MacroStat: View {
    let icon: String; let color: Color; let value: String; let label: String
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.subheadline).foregroundColor(color)
            Text(value).font(.system(size: 17, weight: .bold)).foregroundColor(Color.primaryText)
            Text(label).font(.caption2).foregroundColor(Color.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Meal Section

struct MealSection: View {
    let type:           MealType
    let items:          [MealItemModel]
    let suggestions:    [MealSuggestion]
    let onAdd:          () -> Void
    let onDelete:       (MealItemModel) -> Void
    let onAddSuggestion:(MealSuggestion) -> Void

    @State private var showSuggestions = false

    private var totalCal: Int { items.reduce(0) { $0 + $1.calories } }
    private var mealColor: Color { Color(hex: type.color) }

    var body: some View {
        VStack(spacing: 10) {
            // Section header
            HStack {
                HStack(spacing: 8) {
                    ZStack {
                        Circle().fill(mealColor.opacity(0.15)).frame(width: 32, height: 32)
                        Image(systemName: type.icon).font(.system(size: 14)).foregroundColor(mealColor)
                    }
                    Text(type.rawValue)
                        .font(.system(size: 16, weight: .semibold)).foregroundColor(Color.primaryText)
                    if totalCal > 0 {
                        Text("\(totalCal) kcal").font(.caption).foregroundColor(Color.secondaryText)
                    }
                }
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.3)) { showSuggestions.toggle() }
                } label: {
                    Label("Suggest", systemImage: "sparkles")
                        .font(.caption.bold())
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(mealColor.opacity(0.12))
                        .foregroundColor(mealColor)
                        .clipShape(Capsule())
                }
                Button(action: onAdd) {
                    Image(systemName: "plus.circle.fill").font(.title3).foregroundColor(mealColor)
                }
            }

            // Logged meals
            ForEach(items) { item in MealItemCard(item: item) { onDelete(item) } }

            // Suggestions panel (daily rotation)
            if showSuggestions {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Today's suggestions · refreshes daily")
                        .font(.caption).foregroundColor(Color.secondaryText)

                    ForEach(suggestions) { s in
                        SuggestionRow(suggestion: s, color: mealColor) {
                            withAnimation { onAddSuggestion(s) }
                        }
                    }
                }
                .padding(12)
                .background(Color.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
            }
        }
    }
}

// MARK: - Meal Item Card

struct MealItemCard: View {
    let item: MealItemModel; let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(item.name)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Color.primaryText)
                        if let tag = item.tag {
                            Text(tag)
                                .font(.caption.bold())
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(tagColor(tag).opacity(0.15))
                                .foregroundColor(tagColor(tag))
                                .clipShape(Capsule())
                        }
                    }
                    Text("\(item.calories) kcal")
                        .font(.caption)
                        .foregroundColor(Color.secondaryText)
                }
                Spacer()
                Button(action: onDelete) {
                    Image(systemName: "xmark").font(.caption).foregroundColor(Color.tertiaryText)
                }
            }
            HStack(spacing: 8) {
                MacroPill(icon: "circle.hexagongrid.fill", value: "\(Int(item.protein))g protein", color: Color.brandTeal)
                MacroPill(icon: "leaf.fill",               value: "\(Int(item.carbs))g carbs",     color: Color.brandGreen)
                MacroPill(icon: "drop.fill",               value: "\(Int(item.fat))g fat",         color: Color.brandOrange)
            }
        }
        .cardStyle(padding: 14)
    }

    private func tagColor(_ tag: String) -> Color {
        switch tag.lowercased() {
        case "high protein": return Color.brandOrange
        case "balanced":     return Color.brandGreen
        default:             return Color.brandBlue
        }
    }
}

// MARK: - Suggestion Row + Recipe Sheet

struct SuggestionRow: View {
    let suggestion: MealSuggestion
    let color:      Color
    let onAdd:      () -> Void

    @State private var showRecipe = false
    @State private var showSteps  = false

    private var firstStep: String? {
        suggestion.recipe
            .components(separatedBy: "\n")
            .first { $0.trimmingCharacters(in: .whitespaces).hasPrefix("1.") }?
            .trimmingCharacters(in: .whitespaces)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(suggestion.name)
                            .font(.subheadline.bold())
                            .foregroundColor(Color.primaryText)
                        if let tag = suggestion.tag {
                            Text(tag).font(.caption2.bold())
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Color.brandGreen.opacity(0.12))
                                .foregroundColor(Color.brandGreen)
                                .clipShape(Capsule())
                        }
                    }
                    Text("\(suggestion.calories) kcal · P:\(Int(suggestion.protein))g  C:\(Int(suggestion.carbs))g  F:\(Int(suggestion.fat))g")
                        .font(.caption).foregroundColor(Color.secondaryText)
                }
                Spacer()
                Button(action: onAdd) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3).foregroundColor(color)
                }
            }

            // First step preview
            if let step = firstStep {
                Text(step)
                    .font(.caption)
                    .foregroundColor(Color.secondaryText)
                    .lineLimit(showSteps ? nil : 1)
            }

            HStack(spacing: 14) {
                Button {
                    withAnimation(.spring(response: 0.3)) { showSteps.toggle() }
                } label: {
                    Label(showSteps ? "Hide Steps" : "Quick Steps",
                          systemImage: showSteps ? "chevron.up" : "list.number")
                        .font(.caption.bold())
                        .foregroundColor(color)
                }
                Button { showRecipe = true } label: {
                    Label("Full Recipe", systemImage: "book.pages")
                        .font(.caption.bold())
                        .foregroundColor(color)
                }
            }

            if showSteps {
                recipeStepsView
            }
        }
        .padding(12)
        .background(color.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .sheet(isPresented: $showRecipe) {
            RecipeSheet(suggestion: suggestion)
        }
    }

    private var recipeStepsView: some View {
        let lines = suggestion.recipe
            .components(separatedBy: "\n")
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        return VStack(alignment: .leading, spacing: 3) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(.caption)
                    .foregroundColor(Color.primaryText)
            }
        }
        .padding(10)
        .background(color.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct RecipeSheet: View {
    let suggestion: MealSuggestion
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Macros card
                    HStack(spacing: 0) {
                        MacroCard(icon: "flame.fill",             color: Color.brandOrange,
                                  value: "\(suggestion.calories)", label: "kcal")
                        MacroCard(icon: "circle.hexagongrid.fill", color: Color.brandTeal,
                                  value: "\(Int(suggestion.protein))g", label: "Protein")
                        MacroCard(icon: "leaf.fill",              color: Color.brandGreen,
                                  value: "\(Int(suggestion.carbs))g",   label: "Carbs")
                        MacroCard(icon: "drop.fill",              color: Color.brandPurple,
                                  value: "\(Int(suggestion.fat))g",     label: "Fat")
                    }
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                    if let tag = suggestion.tag {
                        Text(tag)
                            .font(.caption.bold())
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(Color.brandGreen.opacity(0.12))
                            .foregroundColor(Color.brandGreen)
                            .clipShape(Capsule())
                    }

                    // Recipe
                    VStack(alignment: .leading, spacing: 12) {
                        Label("How to Make It", systemImage: "frying.pan")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.primaryText)

                        Text(suggestion.recipe)
                            .font(.system(size: 15))
                            .foregroundColor(Color.primaryText)
                            .lineSpacing(5)
                    }
                    .padding(16)
                    .background(Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)

                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle(suggestion.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct MacroCard: View {
    let icon: String; let color: Color; let value: String; let label: String
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.subheadline).foregroundColor(color)
            Text(value).font(.system(size: 15, weight: .bold)).foregroundColor(Color.primaryText)
            Text(label).font(.caption2).foregroundColor(Color.secondaryText)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
    }
}

// MARK: - Add Meal Sheet (calories auto-calculated)

struct AddMealSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss)      private var dismiss
    let mealType: MealType

    @State private var name    = ""
    @State private var protein = ""
    @State private var carbs   = ""
    @State private var fat     = ""
    @State private var tag     = ""

    private let tags = ["", "High Protein", "Balanced", "Low Carb", "Vegan"]

    private var calculatedCalories: Int {
        let p = Double(protein) ?? 0
        let c = Double(carbs)   ?? 0
        let f = Double(fat)     ?? 0
        return Int(p * 4 + c * 4 + f * 9)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Food Name") {
                    TextField("e.g. Grilled Chicken Salad", text: $name)
                }

                Section {
                    TextField("Protein (g)", text: $protein).keyboardType(.decimalPad)
                    TextField("Carbs (g)",   text: $carbs).keyboardType(.decimalPad)
                    TextField("Fat (g)",     text: $fat).keyboardType(.decimalPad)
                } header: {
                    Text("Macros")
                } footer: {
                    if calculatedCalories > 0 {
                        Text("→ \(calculatedCalories) kcal (protein×4 + carbs×4 + fat×9)")
                            .foregroundColor(Color.brandGreen)
                    }
                }

                Section("Tag (optional)") {
                    Picker("Tag", selection: $tag) {
                        ForEach(tags, id: \.self) { t in Text(t.isEmpty ? "None" : t).tag(t) }
                    }
                }
            }
            .navigationTitle("Add to \(mealType.rawValue)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction)  { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction)  {
                    Button("Add") { save() }
                        .disabled(name.isEmpty || (protein.isEmpty && carbs.isEmpty && fat.isEmpty))
                }
            }
        }
    }

    private func save() {
        context.insert(MealItemModel(
            mealType: mealType, name: name,
            protein: Double(protein) ?? 0,
            carbs:   Double(carbs)   ?? 0,
            fat:     Double(fat)     ?? 0,
            tag:     tag.isEmpty ? nil : tag
        ))
        dismiss()
    }
}

// MARK: - Color from hex

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        self.init(red: Double((int >> 16) & 0xFF) / 255,
                  green: Double((int >> 08) & 0xFF) / 255,
                  blue:  Double((int >> 00) & 0xFF) / 255)
    }
}
