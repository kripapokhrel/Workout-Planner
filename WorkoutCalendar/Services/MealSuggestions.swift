// MealSuggestions.swift
// WorkoutCalendar
// Nepali & North Indian vegetarian (no egg) meals with macros and recipes.
// 5 suggestions per meal type rotate daily.

import Foundation

struct MealSuggestion: Identifiable {
    let id      = UUID()
    let name:     String
    let mealType: MealType
    let protein:  Double
    let carbs:    Double
    let fat:      Double
    let tag:      String?
    let recipe:   String   // step-by-step instructions

    var calories: Int { Int(protein * 4 + carbs * 4 + fat * 9) }
}

enum MealSuggestions {

    static let all: [MealSuggestion] = [

        // ─────────────────────────────────────────────────────
        // BREAKFAST
        // ─────────────────────────────────────────────────────

        MealSuggestion(
            name: "Chiura & Curd (Beaten Rice with Yoghurt)",
            mealType: .breakfast, protein: 9, carbs: 42, fat: 4, tag: "Balanced",
            recipe: """
            1. Rinse 1 cup chiura (beaten rice) in cold water for 30 sec, drain.
            2. Mix with ½ cup plain curd (dahi), a pinch of salt and sugar to taste.
            3. Optionally add sliced banana or mango for sweetness.
            4. Serve immediately — chiura softens quickly.
            Tip: Use thick curd for a creamier texture. Pairs well with achar (pickle).
            """
        ),

        MealSuggestion(
            name: "Sel Roti with Aloo Tarkari",
            mealType: .breakfast, protein: 6, carbs: 52, fat: 5, tag: "Balanced",
            recipe: """
            Sel Roti:
            1. Soak 2 cups rice overnight, grind into smooth batter.
            2. Add sugar, a pinch of cardamom, and enough water for thick pourable batter.
            3. Heat oil in a deep pan. Pour batter in a ring shape using a ladle.
            4. Fry until golden and crisp, flip once. Drain on paper towel.
            Aloo Tarkari:
            1. Boil 2 potatoes, cube them.
            2. Sauté cumin seeds in mustard oil. Add turmeric, cumin powder, salt.
            3. Add potatoes, toss, cook 5 min. Garnish with fresh coriander.
            """
        ),

        MealSuggestion(
            name: "Besan Chilla (Chickpea Crepe)",
            mealType: .breakfast, protein: 14, carbs: 28, fat: 5, tag: "High Protein",
            recipe: """
            1. Mix 1 cup besan (chickpea flour) with ¼ tsp turmeric, ½ tsp cumin, salt, chilli flakes.
            2. Add water gradually to make smooth, pourable batter (like pancake batter).
            3. Fold in finely chopped onion, green chilli, coriander.
            4. Heat a non-stick pan, grease lightly with ghee.
            5. Pour a ladle of batter, spread thin. Cook 2 min each side until golden.
            6. Serve with green chutney or curd.
            """
        ),

        MealSuggestion(
            name: "Dhido with Ghee & Gundruk Achar",
            mealType: .breakfast, protein: 7, carbs: 48, fat: 6, tag: "Balanced",
            recipe: """
            1. Bring 2 cups water to boil in a heavy pan with a pinch of salt.
            2. Gradually add 1 cup buckwheat or corn flour (phaapar/makai pitho) while stirring constantly.
            3. Stir vigorously on low heat for 8–10 min until it pulls away from the sides.
            4. Serve with a spoonful of ghee on top and gundruk achar (fermented leafy green pickle) on the side.
            """
        ),

        MealSuggestion(
            name: "Sattu Drink + Roti",
            mealType: .breakfast, protein: 12, carbs: 45, fat: 4, tag: "High Protein",
            recipe: """
            Sattu Drink:
            1. Mix 3 tbsp roasted chana sattu with 1 glass water.
            2. Add a pinch of black salt, roasted cumin powder, lemon juice.
            3. Stir well. Can be sweetened with jaggery if preferred.
            Roti:
            1. Knead whole wheat flour with water into soft dough.
            2. Roll thin, cook on hot tawa without oil until spots appear.
            3. Apply ghee and serve with pickle or curd.
            """
        ),

        MealSuggestion(
            name: "Oats Upma (North Indian style)",
            mealType: .breakfast, protein: 8, carbs: 38, fat: 5, tag: "Balanced",
            recipe: """
            1. Dry roast 1 cup rolled oats until lightly golden. Set aside.
            2. Heat 1 tsp oil, add mustard seeds, curry leaves, green chilli.
            3. Add chopped onion, cook until translucent. Add grated carrot and peas.
            4. Pour in 1½ cups water with salt and turmeric. Bring to boil.
            5. Add oats, stir on low heat 3–4 min until absorbed. Top with lemon juice.
            """
        ),

        MealSuggestion(
            name: "Moong Dal Chilla",
            mealType: .breakfast, protein: 13, carbs: 26, fat: 4, tag: "High Protein",
            recipe: """
            1. Soak ½ cup yellow moong dal for 2 hrs, drain and blend with minimal water.
            2. Add grated ginger, green chilli, cumin seeds, salt.
            3. Heat non-stick pan, add a few drops of oil.
            4. Pour a ladle of batter, spread thin like a dosa.
            5. Cook 2–3 min until edges lift, flip and cook 1 min more.
            6. Serve with mint chutney or curd.
            """
        ),

        // ─────────────────────────────────────────────────────
        // LUNCH
        // ─────────────────────────────────────────────────────

        MealSuggestion(
            name: "Dal Bhat Tarkari (Classic Nepali Thali)",
            mealType: .lunch, protein: 18, carbs: 62, fat: 5, tag: "Balanced",
            recipe: """
            Dal (Lentil Soup):
            1. Boil 1 cup masoor/toor dal with water, turmeric, salt until soft.
            2. Temper with mustard oil, garlic, dried red chilli, cumin seeds. Pour over dal.
            Bhat (Rice):
            1. Rinse 1 cup rice, cook with 2 cups water and salt.
            Tarkari (Vegetable Curry):
            1. Sauté onion, ginger-garlic paste, tomato in mustard oil.
            2. Add turmeric, coriander powder, salt. Add your choice of veg (potato, cauliflower, spinach).
            3. Simmer until cooked. Serve all together with achar (pickle).
            """
        ),

        MealSuggestion(
            name: "Rajma Chawal",
            mealType: .lunch, protein: 16, carbs: 58, fat: 4, tag: "High Protein",
            recipe: """
            1. Soak 1 cup kidney beans overnight. Pressure cook with water and salt for 4 whistles.
            2. In a pan, heat oil. Add bay leaf, cloves, cardamom.
            3. Add chopped onion, cook golden. Add ginger-garlic paste, cook 2 min.
            4. Add pureed tomatoes, cook until oil separates.
            5. Add coriander powder, cumin powder, garam masala, chilli, salt.
            6. Add cooked beans, simmer 15 min. Garnish with coriander.
            7. Serve with steamed rice and sliced onion.
            """
        ),

        MealSuggestion(
            name: "Paneer Bhurji + 2 Roti",
            mealType: .lunch, protein: 22, carbs: 38, fat: 12, tag: "High Protein",
            recipe: """
            1. Crumble 200g paneer. Set aside.
            2. Heat oil, add cumin seeds. Add chopped onion, cook until golden.
            3. Add ginger-garlic paste, green chilli, chopped tomatoes. Cook until mushy.
            4. Add turmeric, coriander powder, garam masala, salt.
            5. Add crumbled paneer, mix well, cook 3–4 min on medium heat.
            6. Finish with fresh coriander. Serve with whole wheat rotis.
            """
        ),

        MealSuggestion(
            name: "Chole (Chana Masala) + Rice",
            mealType: .lunch, protein: 15, carbs: 60, fat: 5, tag: "Balanced",
            recipe: """
            1. Soak chickpeas overnight, pressure cook until tender.
            2. Heat oil, add whole spices (bay leaf, cinnamon, cloves).
            3. Add onion (cook until dark golden — this is key for chole!).
            4. Add ginger-garlic paste, tomato puree. Cook until oil separates.
            5. Add anardana powder, amchur, chole masala, salt, chilli.
            6. Add chickpeas + cooking water. Simmer 20 min. Mash a few chickpeas to thicken.
            7. Garnish with ginger julienne, coriander. Serve with rice or bhatura.
            """
        ),

        MealSuggestion(
            name: "Soya Chunk Curry + Brown Rice",
            mealType: .lunch, protein: 26, carbs: 52, fat: 5, tag: "High Protein",
            recipe: """
            1. Boil soya chunks in salted water 10 min, squeeze out water, set aside.
            2. Blend onion, tomato, ginger, garlic into smooth paste.
            3. Heat oil, add cumin seeds. Add paste, cook until oil separates (8–10 min).
            4. Add turmeric, coriander, cumin, garam masala, salt.
            5. Add soya chunks, mix well. Add water, simmer 10 min.
            6. Garnish with coriander. Serve with brown rice.
            """
        ),

        MealSuggestion(
            name: "Aloo Gobi + Roti + Raita",
            mealType: .lunch, protein: 10, carbs: 50, fat: 7, tag: "Balanced",
            recipe: """
            Aloo Gobi:
            1. Heat mustard oil until smoking, reduce heat.
            2. Add cumin seeds. Add diced potato and cauliflower florets.
            3. Add turmeric, coriander, amchur, garam masala, salt, green chilli.
            4. Toss well. Cook covered on low heat 12–15 min until tender. Don't add water.
            5. Garnish with coriander.
            Raita:
            1. Whisk 1 cup curd with salt, roasted cumin powder, chopped coriander.
            """
        ),

        MealSuggestion(
            name: "Palak Dal + Rice",
            mealType: .lunch, protein: 14, carbs: 54, fat: 4, tag: "Balanced",
            recipe: """
            1. Wash and blanch 2 cups spinach. Blend into smooth puree.
            2. Cook ½ cup toor dal with water and turmeric until soft.
            3. Heat ghee, add asafoetida (hing), dried red chilli, garlic.
            4. Add spinach puree, cook 3–4 min. Add cooked dal, mix well.
            5. Season with salt, lemon juice. Simmer 5 min.
            6. Serve with steamed rice.
            """
        ),

        MealSuggestion(
            name: "Tofu Makhani + Roti",
            mealType: .lunch, protein: 20, carbs: 36, fat: 10, tag: "High Protein",
            recipe: """
            1. Press and cube 250g firm tofu. Pan-fry until golden on all sides.
            2. Blend cashews (soaked), tomatoes, onion, ginger-garlic into smooth paste.
            3. Cook paste in 1 tsp butter until oil separates.
            4. Add Kashmiri chilli for colour, coriander powder, garam masala, salt.
            5. Add ½ cup water, bring to simmer. Add tofu.
            6. Stir in 2 tbsp low-fat cream. Simmer 5 min. Serve with roti.
            """
        ),

        // ─────────────────────────────────────────────────────
        // DINNER
        // ─────────────────────────────────────────────────────

        MealSuggestion(
            name: "Momos (Steamed Vegetable Dumplings)",
            mealType: .dinner, protein: 12, carbs: 40, fat: 5, tag: "Balanced",
            recipe: """
            Dough:
            1. Mix 2 cups all-purpose flour with salt and water. Knead until smooth.
            Filling:
            1. Finely chop cabbage, carrot, onion, spring onion, ginger.
            2. Mix with tofu or paneer (optional), soy sauce, sesame oil, salt, pepper.
            Assembly:
            1. Roll dough thin, cut circles. Place 1 tsp filling in centre.
            2. Pleat and seal — half-moon or round purse shape.
            Cooking:
            1. Steam on greased steamer basket 10–12 min until translucent.
            Serve with spicy tomato-sesame achar (chutney):
            Blend roasted tomatoes, dried red chilli, garlic, salt, sesame seeds.
            """
        ),

        MealSuggestion(
            name: "Gundruk Soup + Roti",
            mealType: .dinner, protein: 9, carbs: 38, fat: 3, tag: "Balanced",
            recipe: """
            1. Soak dried gundruk (fermented leafy greens) in warm water 15 min. Rinse.
            2. Heat mustard oil, add fenugreek seeds, garlic.
            3. Add chopped onion, tomato. Cook 5 min.
            4. Add soaked gundruk, turmeric, salt. Mix well.
            5. Add 3 cups water, bring to boil. Simmer 15 min.
            6. Add boiled potato or radish for substance.
            7. Serve with whole wheat roti.
            """
        ),

        MealSuggestion(
            name: "Dal Makhani (Light) + Roti",
            mealType: .dinner, protein: 15, carbs: 44, fat: 7, tag: "Balanced",
            recipe: """
            1. Soak whole black lentils (sabut urad) + kidney beans overnight.
            2. Pressure cook until very soft (6–8 whistles).
            3. In a pan, heat 1 tsp butter + oil. Add ginger-garlic paste.
            4. Add tomato puree, cook until dark and thick.
            5. Add cooked dal, chilli powder, garam masala, salt.
            6. Simmer on very low heat 20 min, stirring often.
            7. Add 2 tbsp low-fat cream at the end. Serve with roti.
            """
        ),

        MealSuggestion(
            name: "Palak Paneer + Roti",
            mealType: .dinner, protein: 20, carbs: 26, fat: 11, tag: "High Protein",
            recipe: """
            1. Blanch 3 cups spinach in boiling water 2 min. Transfer to ice water.
            2. Blend spinach with 2 green chillies into smooth paste.
            3. Heat oil, add cumin seeds. Add onion paste, cook golden.
            4. Add ginger-garlic paste, tomato paste. Cook until oil separates.
            5. Add coriander powder, garam masala, salt. Add spinach puree.
            6. Simmer 5 min. Add cubed paneer (pan-fried optional).
            7. Finish with a pinch of kasuri methi. Serve with roti.
            """
        ),

        MealSuggestion(
            name: "Kwati (Mixed Sprout Soup)",
            mealType: .dinner, protein: 16, carbs: 42, fat: 3, tag: "High Protein",
            recipe: """
            1. Soak 9 types of beans/lentils together overnight (or use mixed sprout pack).
            2. Drain, pressure cook until tender (3–4 whistles).
            3. Heat mustard oil, add fenugreek seeds, garlic, ginger.
            4. Add chopped onion until golden. Add tomato, cook until soft.
            5. Add turmeric, coriander powder, cumin, garam masala, salt.
            6. Add cooked sprouts + cooking water. Simmer 15 min.
            7. Garnish with fresh coriander and lime juice.
            Note: Traditional Nepali dish eaten during Janai Purnima festival.
            """
        ),

        MealSuggestion(
            name: "Baingan Bharta + Roti",
            mealType: .dinner, protein: 5, carbs: 30, fat: 5, tag: "Balanced",
            recipe: """
            1. Roast 1 large eggplant directly on flame, turning until fully charred outside.
            2. Cool, peel the charred skin. Mash the pulp.
            3. Heat oil, add cumin seeds, chopped onion — cook golden.
            4. Add ginger, garlic, chopped tomato. Cook until soft.
            5. Add turmeric, chilli powder, salt. Add mashed eggplant.
            6. Mix well, cook 8–10 min. Finish with coriander, a squeeze of lemon.
            """
        ),

        MealSuggestion(
            name: "Lauka (Bottle Gourd) Dal + Rice",
            mealType: .dinner, protein: 13, carbs: 48, fat: 3, tag: "Balanced",
            recipe: """
            1. Peel and cube ½ bottle gourd (lauka/ghiya).
            2. Cook moong dal with turmeric until half done. Add lauka cubes.
            3. Pressure cook 2 whistles until everything is soft.
            4. Temper: heat ghee, add cumin seeds, hing, dried chilli, garlic.
            5. Pour temper over dal. Add salt, stir well. Simmer 5 min.
            6. Serve with plain rice.
            """
        ),

        // ─────────────────────────────────────────────────────
        // SNACKS
        // ─────────────────────────────────────────────────────

        MealSuggestion(
            name: "Furaula / Bara (Lentil Patty)",
            mealType: .snack, protein: 10, carbs: 20, fat: 4, tag: "High Protein",
            recipe: """
            1. Soak black lentils (urad dal) 4 hrs. Grind into thick batter.
            2. Add salt, chopped ginger, green chilli, cumin.
            3. Heat a thin layer of oil in a pan.
            4. Spoon batter, flatten into thick disc shape.
            5. Cook 3–4 min each side until deep golden and crisp.
            6. Serve with achar or curd.
            """
        ),

        MealSuggestion(
            name: "Chatpate (Spiced Puffed Rice)",
            mealType: .snack, protein: 4, carbs: 28, fat: 3, tag: "Balanced",
            recipe: """
            1. Toss 2 cups puffed rice (churmura) in a bowl.
            2. Add finely chopped tomato, onion, cucumber, green chilli.
            3. Add boiled potato cubes.
            4. Season with chilli powder, cumin powder, chaat masala, salt.
            5. Squeeze lime juice. Add 1 tsp mustard oil.
            6. Toss and serve immediately — puffed rice goes soggy fast!
            """
        ),

        MealSuggestion(
            name: "Roasted Chana with Spices",
            mealType: .snack, protein: 9, carbs: 18, fat: 3, tag: "High Protein",
            recipe: """
            1. Rinse 1 cup dried chickpeas or use roasted chana from store.
            For homemade:
            1. Soak chickpeas overnight, pat dry completely.
            2. Toss with 1 tsp oil, salt, cumin powder, chilli powder, amchur.
            3. Spread on baking tray.
            4. Roast at 200°C for 35–40 min, shaking every 10 min.
            5. Cool completely — they crisp as they cool.
            """
        ),

        MealSuggestion(
            name: "Curd with Jaggery & Cardamom",
            mealType: .snack, protein: 8, carbs: 18, fat: 4, tag: "Balanced",
            recipe: """
            1. Take 1 cup thick curd (dahi) in a bowl.
            2. Grate 1 tbsp jaggery (or use jaggery powder) over curd.
            3. Add a pinch of cardamom powder.
            4. Mix gently — don't overmix or curd becomes thin.
            5. Optionally top with chopped nuts (almonds, walnuts).
            6. This is a traditional Nepali pre-meal good-luck snack!
            """
        ),

        MealSuggestion(
            name: "Masala Makhana (Spiced Fox Nuts)",
            mealType: .snack, protein: 4, carbs: 20, fat: 2, tag: "Balanced",
            recipe: """
            1. Dry roast 2 cups makhana (fox nuts/lotus seeds) on low heat until crisp (~5 min).
            2. Remove from pan. Add ½ tsp ghee to pan.
            3. Add roasted makhana back, toss with turmeric, chilli powder, chaat masala, salt.
            4. Cook on low heat 2 min until fragrant.
            5. Cool and store in airtight jar — stays crisp 1 week.
            """
        ),

        MealSuggestion(
            name: "Aloo Ko Achaar (Spiced Potato Snack)",
            mealType: .snack, protein: 3, carbs: 26, fat: 4, tag: "Balanced",
            recipe: """
            1. Boil 2 medium potatoes until tender. Cool, peel, cube.
            2. In a bowl, mix: sesame seeds (toasted), fenugreek seeds (tempered in oil), turmeric.
            3. Add chopped green chilli, fresh coriander, salt.
            4. Squeeze lime. Add 1 tsp mustard oil (raw, for authentic flavour).
            5. Toss everything gently. Serve at room temperature.
            This is a classic Nepali side/snack eaten at any time of day.
            """
        ),
    ]

    // MARK: - Daily rotation (5 per meal type, changes each day)

    static func daily(for type: MealType) -> [MealSuggestion] {
        let filtered = all.filter { $0.mealType == type }
        guard !filtered.isEmpty else { return [] }
        let cal       = Calendar.current
        let dayOfYear = cal.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let seed      = (dayOfYear * 7 + abs(type.rawValue.hashValue)) & 0x7FFFFFFF
        var rng       = SeededRNG(seed: seed)
        var shuffled  = filtered
        shuffled.shuffle(using: &rng)
        return Array(shuffled.prefix(5))
    }
}

// MARK: - Seeded RNG

struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64
    init(seed: Int) { self.state = UInt64(bitPattern: Int64(seed)) ^ 6364136223846793005 }
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}
