import SwiftUI

struct SavedRecipesView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: AppStore
    @State private var selected: Recipe?

    var body: some View {
        NavigationStack {
            Group {
                let saved = store.savedRecipes()
                if saved.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 14) {
                            ForEach(saved) { recipe in
                                row(recipe)
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .background(SkilletTheme.backgroundGradient.ignoresSafeArea())
            .navigationTitle("Saved Recipes")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(SkilletTheme.purpleRich)
                }
            }
            .sheet(item: $selected) { recipe in
                RecipeDetailView(store: store, recipe: recipe)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "heart.circle")
                .font(.largeTitle)
                .foregroundStyle(SkilletTheme.purpleMedium)
            Text("No saved recipes yet")
                .font(.headline)
            Text("Tap the heart on a recipe to save it here.")
                .font(.subheadline)
                .foregroundStyle(SkilletTheme.labelMuted)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }

    private func row(_ recipe: Recipe) -> some View {
        Button {
            selected = recipe
        } label: {
            HStack(spacing: 14) {
                RecipeImage(recipe: recipe, iconSize: 24)
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(SkilletTheme.purpleDeep)
                    Text("\(recipe.mealType.title) · \(recipe.timeMinutes) min")
                        .font(.caption)
                        .foregroundStyle(SkilletTheme.labelMuted)
                }
                Spacer()
                Button {
                    store.toggleSave(recipe.id)
                } label: {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(SkilletTheme.purpleRich)
                }
                .buttonStyle(.plain)
            }
            .padding(12)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
