import Foundation

struct IngredientDef {
    let canonical: String
    let emoji: String
    let category: String
    let unit: String
    let defaultQuantity: Double
    let keywords: [String]
}

enum IngredientCatalog {
    static let all: [IngredientDef] = [
        .init(canonical: "Eggs", emoji: "🥚", category: "dairy", unit: "large", defaultQuantity: 12, keywords: ["egg", "eggs"]),
        .init(canonical: "Spinach", emoji: "🥬", category: "veggies", unit: "bunch", defaultQuantity: 1, keywords: ["spinach"]),
        .init(canonical: "Chicken", emoji: "🍗", category: "meat", unit: "g", defaultQuantity: 500, keywords: ["chicken", "chick"]),
        .init(canonical: "Tomatoes", emoji: "🍅", category: "veggies", unit: "medium", defaultQuantity: 4, keywords: ["tomato", "tomatoes", "roma"]),
        .init(canonical: "Rice", emoji: "🍚", category: "grains", unit: "g", defaultQuantity: 300, keywords: ["rice", "jasmine", "basmati"]),
        .init(canonical: "Cheese", emoji: "🧀", category: "dairy", unit: "g", defaultQuantity: 200, keywords: ["cheese", "cheddar", "feta", "mozzarella", "parmesan"]),
        .init(canonical: "Milk", emoji: "🥛", category: "dairy", unit: "L", defaultQuantity: 1, keywords: ["milk"]),
        .init(canonical: "Butter", emoji: "🧈", category: "dairy", unit: "g", defaultQuantity: 250, keywords: ["butter"]),
        .init(canonical: "Yogurt", emoji: "🥛", category: "dairy", unit: "cup", defaultQuantity: 2, keywords: ["yogurt", "yoghurt", "greek"]),
        .init(canonical: "Bread", emoji: "🍞", category: "grains", unit: "loaf", defaultQuantity: 1, keywords: ["bread", "loaf", "bagel", "toast"]),
        .init(canonical: "Pasta", emoji: "🍝", category: "grains", unit: "g", defaultQuantity: 500, keywords: ["pasta", "spaghetti", "penne", "noodle"]),
        .init(canonical: "Beef", emoji: "🥩", category: "meat", unit: "g", defaultQuantity: 500, keywords: ["beef", "steak", "ground beef", "mince"]),
        .init(canonical: "Salmon", emoji: "🐟", category: "meat", unit: "g", defaultQuantity: 300, keywords: ["salmon", "fish", "tuna"]),
        .init(canonical: "Avocado", emoji: "🥑", category: "veggies", unit: "pcs", defaultQuantity: 2, keywords: ["avocado", "avo"]),
        .init(canonical: "Banana", emoji: "🍌", category: "fruit", unit: "pcs", defaultQuantity: 5, keywords: ["banana"]),
        .init(canonical: "Apple", emoji: "🍎", category: "fruit", unit: "pcs", defaultQuantity: 4, keywords: ["apple"]),
        .init(canonical: "Onion", emoji: "🧅", category: "veggies", unit: "pcs", defaultQuantity: 3, keywords: ["onion"]),
        .init(canonical: "Garlic", emoji: "🧄", category: "veggies", unit: "bulb", defaultQuantity: 1, keywords: ["garlic"]),
        .init(canonical: "Carrot", emoji: "🥕", category: "veggies", unit: "pcs", defaultQuantity: 4, keywords: ["carrot"]),
        .init(canonical: "Pepper", emoji: "🫑", category: "veggies", unit: "pcs", defaultQuantity: 2, keywords: ["pepper", "bell pepper", "capsicum"]),
        .init(canonical: "Potato", emoji: "🥔", category: "veggies", unit: "pcs", defaultQuantity: 5, keywords: ["potato", "potatoes"]),
        .init(canonical: "Lettuce", emoji: "🥬", category: "veggies", unit: "head", defaultQuantity: 1, keywords: ["lettuce", "romaine"]),
        .init(canonical: "Mushroom", emoji: "🍄", category: "veggies", unit: "g", defaultQuantity: 200, keywords: ["mushroom"]),
        .init(canonical: "Corn", emoji: "🌽", category: "veggies", unit: "pcs", defaultQuantity: 3, keywords: ["corn"]),
        .init(canonical: "Lemon", emoji: "🍋", category: "fruit", unit: "pcs", defaultQuantity: 3, keywords: ["lemon", "lime"]),
        .init(canonical: "Shrimp", emoji: "🦐", category: "meat", unit: "g", defaultQuantity: 300, keywords: ["shrimp", "prawn"]),
    ]

    /// TheMealDB ingredient-artwork names that differ from our canonical names.
    private static let mealdbNames: [String: String] = [
        "Eggs": "Egg",
        "Tomatoes": "Tomato",
        "Carrot": "Carrots",
        "Onion": "Onions",
        "Potato": "Potatoes",
        "Mushroom": "Mushrooms",
        "Pepper": "Red Pepper",
        "Shrimp": "Prawns",
        "Banana": "Bananas",
        "Cheese": "Cheddar Cheese",
    ]

    /// Real ingredient photo from TheMealDB; views fall back to emoji if it fails to load.
    static func imageURL(forName name: String) -> URL? {
        let key = name.lowercased()
        guard let def = all.first(where: {
            $0.canonical.lowercased() == key || $0.keywords.contains(key)
        }) else { return nil }

        let mealdb = mealdbNames[def.canonical] ?? def.canonical
        let encoded = mealdb.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? mealdb
        return URL(string: "https://www.themealdb.com/images/ingredients/\(encoded)-Small.png")
    }

    /// Parse raw OCR text lines into recognized pantry items (deduplicated by canonical name).
    static func parse(lines: [String]) -> [PantryItem] {
        var seen = Set<String>()
        var result: [PantryItem] = []

        for raw in lines {
            let line = raw.lowercased()
            for def in all where !seen.contains(def.canonical) {
                if def.keywords.contains(where: { line.contains($0) }) {
                    seen.insert(def.canonical)
                    result.append(
                        PantryItem(
                            id: UUID(),
                            name: def.canonical,
                            emoji: def.emoji,
                            quantity: def.defaultQuantity,
                            unit: def.unit,
                            freshnessLabel: "Fresh",
                            category: def.category
                        )
                    )
                }
            }
        }
        return result
    }
}
