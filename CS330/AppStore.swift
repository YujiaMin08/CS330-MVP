import Foundation
import Combine
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var userName = "Wildcat"
    @Published var userEmail = "Wildcat@u.northwestern.edu"
    @Published var avatarInitial = "W"
    @Published var spiceLevel: Double = 50
    @Published var dayStreak = 7
    @Published var recipesCooked = 24
    @Published var savedMealsCount = 8
    @Published var selectedTab: AppTab = .home
    @Published var showAddItems = false
    @Published var showGenerating = false

    @Published var pantryItems: [PantryItem] = AppStore.defaultPantry
    @Published var cuisines: [CuisinePreference] = AppStore.defaultCuisines
    @Published var mealSchedules: [MealSchedule] = AppStore.defaultMeals
    @Published var savedRecipeIds: Set<UUID> = []
    @Published var generatedRecipes: [GeneratedRecipe] = []
    @Published var cookedHistory: [CookedEntry] = []

    /// Last scan result awaiting user confirmation (Scan flow).
    @Published var lastScannedItems: [PantryItem] = []

    private let recipeCatalog: [Recipe] = AppStore.defaultRecipes
    private var isLoading = false

    init() {
        load()
        generateRecipes()
    }

    static let defaultPantry: [PantryItem] = [
        .init(id: UUID(), name: "Eggs", emoji: "🥚", quantity: 12, unit: "large", freshnessLabel: "Fresh", category: "dairy"),
        .init(id: UUID(), name: "Spinach", emoji: "🥬", quantity: 1, unit: "bunch", freshnessLabel: "2 days", category: "veggies"),
        .init(id: UUID(), name: "Chicken", emoji: "🍗", quantity: 500, unit: "g", freshnessLabel: "4 days", category: "meat"),
        .init(id: UUID(), name: "Tomatoes", emoji: "🍅", quantity: 4, unit: "medium", freshnessLabel: "Fresh", category: "veggies"),
        .init(id: UUID(), name: "Rice", emoji: "🍚", quantity: 300, unit: "g", freshnessLabel: "Pantry", category: "grains"),
        .init(id: UUID(), name: "Cheese", emoji: "🧀", quantity: 200, unit: "g", freshnessLabel: "8 days", category: "dairy"),
    ]

    static let defaultCuisines: [CuisinePreference] = [
        .init(id: "Italian", name: "Italian", enabled: true),
        .init(id: "Japanese", name: "Japanese", enabled: true),
        .init(id: "Mexican", name: "Mexican", enabled: false),
        .init(id: "Thai", name: "Thai", enabled: true),
        .init(id: "Mediterranean", name: "Mediterranean", enabled: false),
        .init(id: "Korean", name: "Korean", enabled: true),
    ]

    static let defaultMeals: [MealSchedule] = [
        .init(id: "breakfast", mealType: .breakfast, timeLabel: "7:30 am", enabled: true, symbol: "sunrise.fill"),
        .init(id: "lunch", mealType: .lunch, timeLabel: "12:30 pm", enabled: true, symbol: "sun.max.fill"),
        .init(id: "dinner", mealType: .dinner, timeLabel: "7:00 pm", enabled: false, symbol: "moon.stars.fill"),
    ]

    static let defaultRecipes: [Recipe] = [
        Recipe(id: rid(1), name: "Spinach & Feta Omelette", mealType: .breakfast, timeMinutes: 12, calories: 320, points: 10, emoji: "🍳",
               heroColors: [Color(red: 1, green: 0.84, blue: 0.50), Color(red: 0.95, green: 0.52, blue: 0.23)],
               ingredientKeys: ["eggs", "spinach", "cheese"],
               instructions: [
                "Crack 3 eggs into a bowl, add a pinch of salt and pepper, and whisk until the yolks and whites are fully combined.",
                "Warm a non-stick pan over medium heat with a little butter. Add a handful of spinach and sauté for about 1 minute until just wilted, then set aside.",
                "Pour the eggs into the same pan, tilting to spread evenly. Let them set for 30–40 seconds without stirring.",
                "Scatter the spinach and crumbled feta over one half. Once the surface is just set, fold the omelette over the filling.",
                "Slide onto a plate and rest for a minute so the cheese melts through before serving.",
               ],
               imageURL: mealImage("yvpuuy1511797244")),
        Recipe(id: rid(2), name: "Honey Chicken Rice Bowl", mealType: .lunch, timeMinutes: 25, calories: 540, points: 15, emoji: "🍛",
               heroColors: [Color(red: 0.95, green: 0.60, blue: 0.35), Color(red: 0.55, green: 0.23, blue: 0.18)],
               ingredientKeys: ["chicken", "rice", "tomatoes"],
               instructions: [
                "Rinse 1 cup of rice until the water runs clear, then cook with 1.5 cups water until fluffy and tender.",
                "Season the chicken with salt and pepper. Sear in a hot oiled pan for 4–5 minutes per side until golden and cooked through.",
                "Stir together 2 tbsp honey and 1 tbsp soy sauce, pour over the chicken, and let it bubble into a sticky glaze.",
                "Slice the chicken and dice fresh tomatoes.",
                "Spoon rice into a bowl, top with the glazed chicken and tomatoes, and drizzle over any remaining glaze.",
               ],
               imageURL: mealImage("tytyxu1515363282")),
        Recipe(id: rid(3), name: "Roasted Tomato Pasta", mealType: .dinner, timeMinutes: 30, calories: 480, points: 15, emoji: "🍝",
               heroColors: [Color(red: 0.91, green: 0.36, blue: 0.30), Color(red: 0.36, green: 0.10, blue: 0.20)],
               ingredientKeys: ["tomatoes", "cheese", "spinach"],
               instructions: [
                "Heat the oven to 200°C / 400°F. Halve the tomatoes, toss with olive oil, salt and pepper, and roast for 18–20 minutes until soft and caramelised.",
                "Meanwhile, boil pasta in well-salted water until al dente. Reserve half a cup of pasta water before draining.",
                "Lightly crush the roasted tomatoes into a quick sauce, loosening with a splash of the pasta water.",
                "Toss the pasta with the tomato sauce and a handful of spinach until the spinach wilts.",
                "Finish with grated cheese and a final drizzle of olive oil before serving.",
               ],
               imageURL: mealImage("syqypv1486981727")),
        Recipe(id: rid(4), name: "Egg Fried Rice", mealType: .lunch, timeMinutes: 18, calories: 410, points: 12, emoji: "🍚",
               heroColors: [Color(red: 1, green: 0.88, blue: 0.51), Color(red: 1, green: 0.72, blue: 0.30)],
               ingredientKeys: ["rice", "eggs", "spinach"],
               instructions: [
                "Use cold, day-old rice for the best texture. Break up any clumps with your fingers.",
                "Heat oil in a wok or large pan over high heat. Add the rice and stir-fry for 2–3 minutes until heated through.",
                "Push the rice to one side, pour beaten eggs into the empty space, and scramble until just set.",
                "Fold in a handful of spinach and toss everything together until the spinach wilts.",
                "Season with soy sauce and a pinch of salt, give it a final toss, and serve hot.",
               ],
               imageURL: mealImage("wuyd2h1765655837")),
        Recipe(id: rid(5), name: "Chicken Spinach Salad", mealType: .lunch, timeMinutes: 15, calories: 380, points: 10, emoji: "🥗",
               heroColors: [Color(red: 0.66, green: 0.90, blue: 0.81), Color(red: 0.34, green: 0.67, blue: 0.57)],
               ingredientKeys: ["chicken", "spinach", "tomatoes"],
               instructions: [
                "Season the chicken and grill or pan-sear for about 5 minutes per side until cooked through, then let it rest.",
                "While it rests, wash the spinach and quarter the tomatoes.",
                "Whisk a simple dressing from olive oil, lemon juice, salt and pepper.",
                "Toss the spinach and tomatoes with the dressing in a large bowl.",
                "Slice the chicken, lay it over the salad, and serve immediately.",
               ],
               imageURL: mealImage("k29viq1585565980")),
        Recipe(id: rid(6), name: "Cheesy Tomato Bake", mealType: .dinner, timeMinutes: 35, calories: 520, points: 14, emoji: "🧀",
               heroColors: [Color(red: 1, green: 0.95, blue: 0.46), Color(red: 0.98, green: 0.66, blue: 0.15)],
               ingredientKeys: ["cheese", "tomatoes", "eggs"],
               instructions: [
                "Heat the oven to 190°C / 375°F and lightly grease a baking dish.",
                "Slice the tomatoes and layer them across the bottom of the dish, seasoning with salt, pepper and a little olive oil.",
                "Make small wells between the tomatoes and crack an egg into each one.",
                "Cover generously with grated cheese.",
                "Bake for 18–22 minutes until the eggs are just set and the cheese is golden and bubbling.",
               ],
               imageURL: mealImage("qwrtut1468418027")),
        Recipe(id: rid(7), name: "Tomato Egg Toast", mealType: .breakfast, timeMinutes: 10, calories: 290, points: 9, emoji: "🍞",
               heroColors: [Color(red: 1, green: 0.80, blue: 0.45), Color(red: 0.95, green: 0.45, blue: 0.30)],
               ingredientKeys: ["eggs", "tomatoes"],
               instructions: [
                "Toast 2 slices of bread until golden and crisp.",
                "Heat a little oil or butter in a pan and fry the eggs sunny-side up until the whites are set.",
                "Slice the tomatoes thinly and season with a pinch of salt.",
                "Layer the tomato slices over the toast, then top each with a fried egg.",
                "Finish with cracked black pepper and serve right away.",
               ],
               imageURL: mealImage("hqaejl1695738653")),
        Recipe(id: rid(8), name: "Cheesy Spinach Scramble", mealType: .breakfast, timeMinutes: 9, calories: 310, points: 9, emoji: "🧈",
               heroColors: [Color(red: 1, green: 0.86, blue: 0.55), Color(red: 0.90, green: 0.58, blue: 0.25)],
               ingredientKeys: ["eggs", "spinach", "cheese"],
               instructions: [
                "Whisk the eggs with a splash of milk, salt and pepper.",
                "Melt a little butter in a non-stick pan over low-medium heat.",
                "Pour in the eggs and stir gently and continuously so they cook into soft, creamy curds.",
                "When the eggs are almost set, fold in a handful of spinach until just wilted.",
                "Stir through grated cheese off the heat so it melts, then serve immediately.",
               ],
               imageURL: mealImage("0y6uvc1763258983")),
        Recipe(id: rid(9), name: "Chicken Rice Casserole", mealType: .dinner, timeMinutes: 40, calories: 560, points: 16, emoji: "🥘",
               heroColors: [Color(red: 0.90, green: 0.50, blue: 0.30), Color(red: 0.45, green: 0.18, blue: 0.16)],
               ingredientKeys: ["chicken", "rice", "cheese"],
               instructions: [
                "Heat the oven to 190°C / 375°F. Season the chicken and brown the pieces in an oven-proof pan for a few minutes per side.",
                "Add the rice and stir for a minute to coat it in the pan juices.",
                "Pour in enough stock to cover the rice (about 2 cups), bring to a simmer, then cover.",
                "Transfer to the oven and bake for about 20 minutes until the rice is tender and the liquid absorbed.",
                "Scatter cheese over the top and bake uncovered for 5 more minutes until melted and golden.",
               ],
               imageURL: mealImage("wvpsxx1468256321")),
    ]

    /// Builds a TheMealDB meal photo URL (medium size) from its image id.
    /// Source: TheMealDB (free for development/educational use, key `1`).
    private static func mealImage(_ id: String) -> URL? {
        URL(string: "https://www.themealdb.com/images/media/meals/\(id).jpg/medium")
    }

    /// Stable, deterministic recipe IDs so saved recipes survive app restarts.
    private static func rid(_ n: Int) -> UUID {
        UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", n))!
    }

    static let receiptItems: [PantryItem] = defaultPantry

    func scanReceipt() {
        mergePantry(AppStore.receiptItems)
    }

    /// Demo fallback used when no real photo is available (renders/uses sample items).
    func demoScanItems() -> [PantryItem] {
        AppStore.receiptItems.map {
            PantryItem(id: UUID(), name: $0.name, emoji: $0.emoji, quantity: $0.quantity,
                       unit: $0.unit, freshnessLabel: "Fresh", category: $0.category)
        }
    }

    func confirmScannedItems(_ items: [PantryItem]) {
        mergePantry(items)
        lastScannedItems = []
    }

    func mergePantry(_ items: [PantryItem]) {
        for item in items {
            if let idx = pantryItems.firstIndex(where: { $0.name == item.name }) {
                pantryItems[idx].quantity = item.quantity
                pantryItems[idx].freshnessLabel = item.freshnessLabel
            } else {
                pantryItems.append(item)
            }
        }
        persist()
    }

    func removePantryItem(_ id: UUID) {
        pantryItems.removeAll { $0.id == id }
        persist()
    }

    func addBatch(_ batch: [BatchItem]) {
        let mapped = batch.map {
            PantryItem(id: UUID(), name: $0.name, emoji: $0.emoji, quantity: $0.quantity, unit: $0.unit, freshnessLabel: "Fresh", category: "other")
        }
        mergePantry(mapped)
    }

    /// Builds today's full menu: the best-matching recipes for every meal type.
    /// The Recipes screen then filters this locally by Breakfast / Lunch / Dinner.
    func generateRecipes() {
        let pantryKeys = pantryItems.map { normalize($0.name) }
        let enabledCuisines = Set(cuisines.filter(\.enabled).map(\.name))

        func evaluate(_ recipe: Recipe) -> (matched: Int, score: Double) {
            let matched = recipe.ingredientKeys.filter { key in
                pantryKeys.contains { $0.contains(normalize(key)) || normalize(key).contains($0) }
            }.count
            var bonus = 0.0
            if enabledCuisines.contains("Italian") && recipe.name.contains("Pasta") { bonus += 0.1 }
            if enabledCuisines.contains("Japanese") && recipe.name.contains("Rice") { bonus += 0.1 }
            let score = Double(matched) / Double(max(recipe.ingredientKeys.count, 1)) + bonus
            return (matched, score)
        }

        var menu: [GeneratedRecipe] = []
        for meal in MealType.allCases {
            let ranked = recipeCatalog
                .filter { $0.mealType == meal }
                .map { ($0, evaluate($0)) }
                .sorted { $0.1.score > $1.1.score }
                .prefix(2)
            menu += ranked.map {
                GeneratedRecipe(recipe: $0.0, usesMatched: $0.1.matched, usesTotal: pantryItems.count)
            }
        }
        generatedRecipes = menu
    }

    func isSaved(_ recipeId: UUID) -> Bool {
        savedRecipeIds.contains(recipeId)
    }

    func toggleSave(_ recipeId: UUID) {
        if savedRecipeIds.contains(recipeId) {
            savedRecipeIds.remove(recipeId)
            savedMealsCount = max(0, savedMealsCount - 1)
        } else {
            savedRecipeIds.insert(recipeId)
            savedMealsCount += 1
        }
        persist()
    }

    func savedRecipes() -> [Recipe] {
        recipeCatalog.filter { savedRecipeIds.contains($0.id) }
    }

    func recipe(for id: UUID) -> Recipe? {
        recipeCatalog.first { $0.id == id }
    }

    /// Cooking closes the loop: it consumes matched pantry ingredients and bumps stats.
    func cookRecipe(_ recipeId: UUID) {
        guard let recipe = recipeCatalog.first(where: { $0.id == recipeId }) else { return }
        for key in recipe.ingredientKeys {
            let nKey = normalize(key)
            if let idx = pantryItems.firstIndex(where: {
                let n = normalize($0.name)
                return n.contains(nKey) || nKey.contains(n)
            }) {
                pantryItems[idx].quantity -= 1
                if pantryItems[idx].quantity <= 0 {
                    pantryItems.remove(at: idx)
                }
            }
        }
        recipesCooked += 1
        dayStreak = max(dayStreak, 1)
        cookedHistory.insert(CookedEntry(recipeId: recipeId, date: Date()), at: 0)
        persist()
    }

    func cookedRecipes() -> [(entry: CookedEntry, recipe: Recipe)] {
        cookedHistory.compactMap { entry in
            recipe(for: entry.recipeId).map { (entry, $0) }
        }
    }

    func toggleCuisine(_ name: String) {
        guard let idx = cuisines.firstIndex(where: { $0.name == name }) else { return }
        cuisines[idx].enabled.toggle()
        persist()
    }

    func toggleMeal(_ id: String) {
        guard let idx = mealSchedules.firstIndex(where: { $0.id == id }) else { return }
        mealSchedules[idx].enabled.toggle()
        persist()
    }

    private func normalize(_ value: String) -> String {
        value.lowercased().filter { $0.isLetter }
    }

    // MARK: - Persistence

    private struct PersistedState: Codable {
        var pantryItems: [PantryItem]
        var cuisines: [CuisinePreference]
        var mealSchedules: [MealSchedule]
        var savedRecipeIds: [UUID]
        var cookedHistory: [CookedEntry]
        var dayStreak: Int
        var recipesCooked: Int
        var savedMealsCount: Int
        var spiceLevel: Double
    }

    private static let storageKey = "skillet.state.v2"

    func persist() {
        guard !isLoading else { return }
        let state = PersistedState(
            pantryItems: pantryItems,
            cuisines: cuisines,
            mealSchedules: mealSchedules,
            savedRecipeIds: Array(savedRecipeIds),
            cookedHistory: cookedHistory,
            dayStreak: dayStreak,
            recipesCooked: recipesCooked,
            savedMealsCount: savedMealsCount,
            spiceLevel: spiceLevel
        )
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: AppStore.storageKey)
        }
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: AppStore.storageKey),
            let state = try? JSONDecoder().decode(PersistedState.self, from: data)
        else { return }

        isLoading = true
        pantryItems = state.pantryItems
        cuisines = state.cuisines
        mealSchedules = state.mealSchedules
        savedRecipeIds = Set(state.savedRecipeIds)
        cookedHistory = state.cookedHistory
        dayStreak = state.dayStreak
        recipesCooked = state.recipesCooked
        savedMealsCount = state.savedMealsCount
        spiceLevel = state.spiceLevel
        isLoading = false
    }
}

enum MealFilter: String, CaseIterable, Identifiable {
    case all, breakfast, lunch, dinner

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .breakfast: "Breakfast"
        case .lunch: "Lunch"
        case .dinner: "Dinner"
        }
    }

    var mealType: MealType? {
        switch self {
        case .all: nil
        case .breakfast: .breakfast
        case .lunch: .lunch
        case .dinner: .dinner
        }
    }
}
