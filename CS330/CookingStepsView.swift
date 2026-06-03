import SwiftUI

struct CookingStepsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: AppStore
    let recipe: Recipe

    @State private var cooked = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                stepsList
                footer
            }
            .padding(20)
            .padding(.bottom, 24)
        }
        .background(SkilletTheme.backgroundGradient.ignoresSafeArea())
        .navigationTitle(recipe.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("LET'S COOK")
                .font(.caption.weight(.bold))
                .foregroundStyle(SkilletTheme.purpleRich)
            Text(recipe.name)
                .font(.title2.bold())
                .foregroundStyle(SkilletTheme.purpleDeep)
            Text("\(recipe.instructions.count) steps · \(recipe.timeMinutes) min")
                .font(.subheadline)
                .foregroundStyle(SkilletTheme.labelMuted)
        }
    }

    private var stepsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(recipe.instructions.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 14) {
                    Text("\(index + 1)")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(SkilletTheme.purpleRich)
                        .clipShape(Circle())
                    Text(step)
                        .font(.body)
                        .foregroundStyle(SkilletTheme.purpleDeep)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(16)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 10) {
            if cooked {
                Label("Pantry updated and stats bumped.", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(SkilletTheme.success)
            }
            PrimaryButton(cooked ? "Done" : "Mark as Cooked", systemImage: cooked ? "checkmark" : "fork.knife") {
                if cooked {
                    dismiss()
                } else {
                    store.cookRecipe(recipe.id)
                    withAnimation { cooked = true }
                }
            }
        }
        .padding(.top, 4)
    }
}
