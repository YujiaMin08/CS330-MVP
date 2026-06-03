import SwiftUI

struct RecipeDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: AppStore
    let recipe: Recipe

    @State private var goCooking = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    hero
                    VStack(alignment: .leading, spacing: 20) {
                        titleHeader
                        statsRow
                        ingredientsSection
                        startCookingAction
                    }
                    .padding(20)
                }
                .padding(.bottom, 24)
            }
            .background(SkilletTheme.backgroundGradient.ignoresSafeArea())
            .navigationDestination(isPresented: $goCooking) {
                CookingStepsView(store: store, recipe: recipe)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(SkilletTheme.purpleRich)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        store.toggleSave(recipe.id)
                    } label: {
                        Image(systemName: store.isSaved(recipe.id) ? "heart.fill" : "heart")
                            .foregroundStyle(SkilletTheme.purpleRich)
                    }
                }
            }
        }
    }

    private var hero: some View {
        RecipeImage(recipe: recipe, iconSize: 64)
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .clipped()
    }

    private var titleHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(recipe.mealType.label)
                .font(.caption.weight(.bold))
                .foregroundStyle(SkilletTheme.purpleRich)
            Text(recipe.name)
                .font(.title.bold())
                .foregroundStyle(SkilletTheme.purpleDeep)
        }
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            StatPill(value: "\(recipe.timeMinutes)m", label: "Time", systemImage: "clock")
            StatPill(value: "\(recipe.calories)", label: "Calories", systemImage: "flame.fill")
            StatPill(value: "+\(recipe.points)", label: "Points", systemImage: "star.fill")
        }
    }

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ingredients")
                .font(.headline)
            ForEach(recipe.ingredientKeys, id: \.self) { key in
                let have = hasIngredient(key)
                HStack {
                    Image(systemName: have ? "checkmark.circle.fill" : "cart.badge.plus")
                        .foregroundStyle(have ? SkilletTheme.success : SkilletTheme.orangeFire)
                    Text(key.capitalized)
                        .font(.subheadline)
                    Spacer()
                    Text(have ? "In pantry" : "Need to buy")
                        .font(.caption)
                        .foregroundStyle(SkilletTheme.labelMuted)
                }
                .padding(12)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    private var startCookingAction: some View {
        VStack(spacing: 8) {
            PrimaryButton("Start Cooking", systemImage: "flame.fill") {
                goCooking = true
            }
            Text("Opens the full step-by-step guide.")
                .font(.caption)
                .foregroundStyle(SkilletTheme.labelMuted)
        }
        .padding(.top, 4)
    }

    private func hasIngredient(_ key: String) -> Bool {
        let nKey = key.lowercased().filter { $0.isLetter }
        return store.pantryItems.contains { item in
            let n = item.name.lowercased().filter { $0.isLetter }
            return n.contains(nKey) || nKey.contains(n)
        }
    }
}
