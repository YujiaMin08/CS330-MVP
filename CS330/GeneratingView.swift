import SwiftUI

struct GeneratingView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: AppStore
    @State private var step = 0
    @State private var done = false

    private let steps = [
        "Reading your pantry…",
        "Matching cuisines…",
        "Building today's menu…",
    ]

    var body: some View {
        ZStack {
            SkilletTheme.purpleDeep.ignoresSafeArea()
            VStack(spacing: 28) {
                Spacer()
                orb
                Text("Creating your menu")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                VStack(spacing: 12) {
                    ForEach(steps.indices, id: \.self) { index in
                        HStack {
                            Image(systemName: index <= step ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(index <= step ? SkilletTheme.success : .white.opacity(0.4))
                            Text(steps[index])
                                .foregroundStyle(.white.opacity(index <= step ? 1 : 0.5))
                            Spacer()
                        }
                    }
                }
                .padding(20)
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal, 24)
                Spacer()
                if done {
                    PrimaryButton("See Recipes", systemImage: "fork.knife") {
                        store.selectedTab = .recipes
                        dismiss()
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
            floatingIngredients
        }
        .task { await runGeneration() }
    }

    private var orb: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [SkilletTheme.purpleMedium, SkilletTheme.purpleRich, SkilletTheme.purpleDeep],
                        center: .center,
                        startRadius: 10,
                        endRadius: 90
                    )
                )
                .frame(width: 160, height: 160)
                .shadow(color: SkilletTheme.purple.opacity(0.6), radius: 30)
            Image(systemName: "sparkles")
                .font(.system(size: 52, weight: .light))
                .foregroundStyle(.white)
        }
    }

    private var floatingIngredients: some View {
        ZStack {
            ForEach(Array(store.pantryItems.prefix(5).enumerated()), id: \.offset) { index, item in
                IngredientImage(name: item.name, size: 40)
                    .padding(8)
                    .background(.white.opacity(0.9))
                    .clipShape(Circle())
                    .offset(x: CGFloat(index * 44 - 90), y: CGFloat(index * -32 - 130))
                    .opacity(0.85)
            }
        }
    }

    private func runGeneration() async {
        for i in steps.indices {
            try? await Task.sleep(for: .seconds(0.9))
            step = i
        }
        store.generateRecipes()
        try? await Task.sleep(for: .seconds(0.5))
        done = true
    }
}
