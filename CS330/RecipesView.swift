import SwiftUI

struct RecipesView: View {
    @ObservedObject var store: AppStore
    @State private var filter: MealFilter = .all
    @State private var selected: Recipe?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Today's Menu")
                    .font(.title2.bold())
                    .foregroundStyle(SkilletTheme.purpleDeep)
                filterRow
                if displayedRecipes.isEmpty {
                    emptyState
                } else {
                    ForEach(displayedRecipes) { item in
                        Button {
                            selected = item.recipe
                        } label: {
                            recipeCard(item)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 90)
        }
        .onAppear {
            if store.generatedRecipes.isEmpty {
                store.generateRecipes()
            }
        }
        .sheet(item: $selected) { recipe in
            RecipeDetailView(store: store, recipe: recipe)
        }
    }

    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(MealFilter.allCases) { meal in
                    ChipButton(title: meal.title, selected: filter == meal) {
                        withAnimation(.easeInOut(duration: 0.2)) { filter = meal }
                    }
                }
            }
        }
    }

    private var displayedRecipes: [GeneratedRecipe] {
        guard let mealType = filter.mealType else { return store.generatedRecipes }
        return store.generatedRecipes.filter { $0.recipe.mealType == mealType }
    }

    private var emptyState: some View {
        SkilletCard {
            VStack(spacing: 12) {
                Image(systemName: "fork.knife.circle")
                    .font(.largeTitle)
                    .foregroundStyle(SkilletTheme.purpleMedium)
                Text("No recipes yet")
                    .font(.headline)
                Text("Scan a receipt or generate from your pantry.")
                    .font(.subheadline)
                    .foregroundStyle(SkilletTheme.labelMuted)
                    .multilineTextAlignment(.center)
                PrimaryButton("Generate Now", systemImage: "sparkles") {
                    store.showGenerating = true
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func recipeCard(_ item: GeneratedRecipe) -> some View {
        let recipe = item.recipe
        let saved = store.savedRecipeIds.contains(recipe.id)
        return VStack(alignment: .leading, spacing: 0) {
            RecipeImage(recipe: recipe, iconSize: 44)
                .frame(maxWidth: .infinity)
                .frame(height: 150)
                .clipped()
                .overlay(alignment: .topTrailing) {
                    HStack(spacing: 8) {
                        Text("+\(recipe.points) pts")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(SkilletTheme.purpleDeep)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.white.opacity(0.92))
                            .clipShape(Capsule())
                        Button {
                            store.toggleSave(recipe.id)
                        } label: {
                            Image(systemName: saved ? "heart.fill" : "heart")
                                .foregroundStyle(saved ? SkilletTheme.purpleRich : SkilletTheme.purpleDeep)
                                .padding(8)
                                .background(.white.opacity(0.92))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(12)
                }
            VStack(alignment: .leading, spacing: 8) {
                Text(recipe.mealType.label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(SkilletTheme.purpleRich)
                Text(recipe.name)
                    .font(.headline)
                Text("Uses \(item.usesMatched)/\(item.usesTotal) pantry items · \(recipe.timeMinutes) min · \(recipe.calories) cal")
                    .font(.caption)
                    .foregroundStyle(SkilletTheme.labelMuted)
                Button("Mark as cooked") {
                    store.cookRecipe(recipe.id)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(SkilletTheme.purpleRich)
            }
            .padding(16)
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: SkilletTheme.purple.opacity(0.08), radius: 12, y: 4)
    }
}
