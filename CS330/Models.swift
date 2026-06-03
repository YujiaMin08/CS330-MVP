import Foundation
import SwiftUI

struct PantryItem: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var emoji: String
    var quantity: Double
    var unit: String
    var freshnessLabel: String
    var category: String
}

struct Recipe: Identifiable, Hashable {
    let id: UUID
    var name: String
    var mealType: MealType
    var timeMinutes: Int
    var calories: Int
    var points: Int
    var emoji: String
    var heroColors: [Color]
    var ingredientKeys: [String]
    var instructions: [String]
    var imageURL: URL?
}

struct GeneratedRecipe: Identifiable, Hashable {
    let recipe: Recipe
    var usesMatched: Int
    var usesTotal: Int

    var id: UUID { recipe.id }
}

enum MealType: String, CaseIterable, Identifiable, Codable {
    case breakfast, lunch, dinner

    var id: String { rawValue }

    var title: String {
        switch self {
        case .breakfast: "Breakfast"
        case .lunch: "Lunch"
        case .dinner: "Dinner"
        }
    }

    var label: String { rawValue.uppercased() }
}

enum AppTab: Hashable {
    case home, scan, recipes, profile
}

struct CuisinePreference: Identifiable, Hashable, Codable {
    let id: String
    var name: String
    var enabled: Bool
}

struct MealSchedule: Identifiable, Hashable, Codable {
    let id: String
    var mealType: MealType
    var timeLabel: String
    var enabled: Bool
    var symbol: String
}

struct BatchItem: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var emoji: String
    var quantity: Double
    var unit: String
}

struct CookedEntry: Identifiable, Hashable, Codable {
    var id = UUID()
    var recipeId: UUID
    var date: Date
}
