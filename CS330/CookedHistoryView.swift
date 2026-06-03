import SwiftUI

struct CookedHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: AppStore
    @State private var selected: Recipe?

    var body: some View {
        NavigationStack {
            Group {
                let history = store.cookedRecipes()
                if history.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 14) {
                            ForEach(history, id: \.entry.id) { item in
                                row(item.entry, item.recipe)
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .background(SkilletTheme.backgroundGradient.ignoresSafeArea())
            .navigationTitle("Cooking History")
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
            Image(systemName: "fork.knife.circle")
                .font(.largeTitle)
                .foregroundStyle(SkilletTheme.purpleMedium)
            Text("Nothing cooked yet")
                .font(.headline)
            Text("Recipes you mark as cooked will show up here.")
                .font(.subheadline)
                .foregroundStyle(SkilletTheme.labelMuted)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }

    private func row(_ entry: CookedEntry, _ recipe: Recipe) -> some View {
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
                    Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(SkilletTheme.labelMuted)
                }
                Spacer()
                Text("+\(recipe.points)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(SkilletTheme.purpleRich)
            }
            .padding(12)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
