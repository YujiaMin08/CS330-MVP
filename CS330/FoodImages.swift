import SwiftUI

/// Real dish photo (TheMealDB) with a graceful gradient + line-icon fallback while loading or on failure.
struct RecipeImage: View {
    let recipe: Recipe
    var iconSize: CGFloat = 40

    var body: some View {
        ZStack {
            fallback
            if let url = recipe.imageURL {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .scaledToFill()
                    }
                }
            }
        }
        .clipped()
    }

    private var fallback: some View {
        LinearGradient(colors: recipe.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing)
            .overlay {
                Image(systemName: "fork.knife")
                    .font(.system(size: iconSize, weight: .light))
                    .foregroundStyle(.white.opacity(0.85))
            }
    }
}

/// Real ingredient photo (TheMealDB) with a neutral line-icon fallback.
struct IngredientImage: View {
    let name: String
    var size: CGFloat = 32

    var body: some View {
        Group {
            if let url = IngredientCatalog.imageURL(forName: name) {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image.resizable().scaledToFit()
                    } else {
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
    }

    private var placeholder: some View {
        Image(systemName: "basket")
            .font(.system(size: size * 0.55, weight: .regular))
            .foregroundStyle(SkilletTheme.purpleMedium)
    }
}
