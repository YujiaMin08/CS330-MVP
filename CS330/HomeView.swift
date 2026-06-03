import SwiftUI

struct HomeView: View {
    @ObservedObject var store: AppStore
    @State private var showCooked = false
    @State private var showSaved = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                statsRow
                scanCard
                pantrySection
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 90)
        }
        .sheet(isPresented: $showCooked) {
            CookedHistoryView(store: store)
        }
        .sheet(isPresented: $showSaved) {
            SavedRecipesView(store: store)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(greeting), \(store.userName)")
                .font(.title2.bold())
                .foregroundStyle(SkilletTheme.purpleDeep)
            Text("What's cooking today?")
                .foregroundStyle(SkilletTheme.labelMuted)
        }
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: "Good morning"
        case 12..<17: "Good afternoon"
        default: "Good evening"
        }
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            StatPill(value: "\(store.dayStreak)", label: "Day streak", systemImage: "flame.fill")
            StatPill(value: "\(store.recipesCooked)", label: "Cooked", systemImage: "fork.knife") {
                showCooked = true
            }
            StatPill(value: "\(store.savedMealsCount)", label: "Saved", systemImage: "heart.fill") {
                showSaved = true
            }
        }
    }

    private var scanCard: some View {
        SkilletCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: "doc.text.viewfinder")
                        .font(.title)
                        .foregroundStyle(SkilletTheme.purpleRich)
                    Spacer()
                    Text("AI Scan")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(SkilletTheme.purpleRich)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(SkilletTheme.purpleMist)
                        .clipShape(Capsule())
                }
                Text("Scan your receipt")
                    .font(.headline)
                Text("Turn groceries into breakfast, lunch & dinner ideas.")
                    .font(.subheadline)
                    .foregroundStyle(SkilletTheme.labelMuted)
                PrimaryButton("Scan Receipt", systemImage: "camera.viewfinder") {
                    store.selectedTab = .scan
                }
                Button("Add items manually") {
                    store.showAddItems = true
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(SkilletTheme.purpleRich)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var pantrySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Your Pantry")
                    .font(.headline)
                Spacer()
                Text("\(store.pantryItems.count) items")
                    .font(.caption)
                    .foregroundStyle(SkilletTheme.labelMuted)
            }
            if store.pantryItems.isEmpty {
                Text("Your pantry is empty. Scan a receipt or add items to get started.")
                    .font(.subheadline)
                    .foregroundStyle(SkilletTheme.labelMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(store.pantryItems) { item in
                        pantryTile(item)
                            .contextMenu {
                                Button(role: .destructive) {
                                    store.removePantryItem(item.id)
                                } label: {
                                    Label("Remove", systemImage: "trash")
                                }
                            }
                    }
                }
            }
            PrimaryButton("Generate Recipes", systemImage: "sparkles") {
                store.showGenerating = true
            }
        }
    }

    private func pantryTile(_ item: PantryItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            IngredientImage(name: item.name, size: 36)
            Text(item.name).font(.subheadline.weight(.semibold))
            Text("\(formatQty(item.quantity)) \(item.unit)")
                .font(.caption)
                .foregroundStyle(SkilletTheme.labelMuted)
            Text(item.freshnessLabel)
                .font(.caption2.weight(.medium))
                .foregroundStyle(SkilletTheme.purpleRich)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(SkilletTheme.purpleMist, lineWidth: 1)
        }
    }

    private func formatQty(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(value)) : String(format: "%.1f", value)
    }
}
