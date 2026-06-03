import SwiftUI

struct ProfileView: View {
    @ObservedObject var store: AppStore
    @State private var showSaved = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                avatarSection
                statsRing
                savedButton
                cuisinesSection
                spiceSection
                mealsSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 90)
        }
        .sheet(isPresented: $showSaved) {
            SavedRecipesView(store: store)
        }
    }

    private var savedButton: some View {
        Button {
            showSaved = true
        } label: {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundStyle(SkilletTheme.purpleRich)
                Text("View saved recipes")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(store.savedRecipes().count)")
                    .font(.subheadline)
                    .foregroundStyle(SkilletTheme.labelMuted)
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(SkilletTheme.labelMuted)
            }
            .foregroundStyle(SkilletTheme.purpleDeep)
            .padding(16)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var avatarSection: some View {
        VStack(spacing: 8) {
            Text(store.avatarInitial)
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
                .frame(width: 80, height: 80)
                .background(SkilletTheme.ctaGradient)
                .clipShape(Circle())
            Text(store.userName)
                .font(.title3.bold())
            Text(store.userEmail)
                .font(.subheadline)
                .foregroundStyle(SkilletTheme.labelMuted)
        }
        .frame(maxWidth: .infinity)
    }

    private var statsRing: some View {
        SkilletCard {
            HStack(spacing: 0) {
                ringStat(value: store.dayStreak, label: "Streak", color: SkilletTheme.orangeFire)
                ringStat(value: store.recipesCooked, label: "Cooked", color: SkilletTheme.purpleRich)
                ringStat(value: store.savedMealsCount, label: "Saved", color: SkilletTheme.purpleMedium)
            }
        }
    }

    private func ringStat(value: Int, label: String, color: Color) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 6)
                    .frame(width: 64, height: 64)
                Circle()
                    .trim(from: 0, to: min(Double(value) / 30.0, 1.0))
                    .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 64, height: 64)
                Text("\(value)")
                    .font(.headline)
            }
            Text(label)
                .font(.caption)
                .foregroundStyle(SkilletTheme.labelMuted)
        }
        .frame(maxWidth: .infinity)
    }

    private var cuisinesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Favorite cuisines").font(.headline)
            FlowLayout(spacing: 8) {
                ForEach(store.cuisines) { cuisine in
                    ChipButton(title: cuisine.name, selected: cuisine.enabled) {
                        store.toggleCuisine(cuisine.name)
                    }
                }
            }
        }
    }

    private var spiceSection: some View {
        SkilletCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Spice level").font(.headline)
                    Spacer()
                    Text(spiceLabel).font(.subheadline.weight(.medium)).foregroundStyle(SkilletTheme.purpleRich)
                }
                Slider(value: $store.spiceLevel, in: 0...100)
                    .tint(SkilletTheme.purpleRich)
                    .onChange(of: store.spiceLevel) { _, _ in store.persist() }
                HStack {
                    Label("Mild", systemImage: "leaf.fill")
                    Spacer()
                    Label("Hot", systemImage: "flame.fill")
                }
                .font(.caption)
                .foregroundStyle(SkilletTheme.labelMuted)
            }
        }
    }

    private var spiceLabel: String {
        switch store.spiceLevel {
        case 0..<34: "Mild"
        case 34..<67: "Medium"
        default: "Hot"
        }
    }

    private var mealsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Meal schedule").font(.headline)
            ForEach(store.mealSchedules) { meal in
                HStack {
                    Image(systemName: meal.symbol)
                        .font(.title3)
                        .foregroundStyle(SkilletTheme.purpleRich)
                        .frame(width: 28)
                    VStack(alignment: .leading) {
                        Text(meal.mealType.title).font(.subheadline.weight(.semibold))
                        Text(meal.timeLabel).font(.caption).foregroundStyle(SkilletTheme.labelMuted)
                    }
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { meal.enabled },
                        set: { _ in store.toggleMeal(meal.id) }
                    ))
                    .labelsHidden()
                    .tint(SkilletTheme.purpleRich)
                }
                .padding(14)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }
}
