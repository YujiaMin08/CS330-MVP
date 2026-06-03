import SwiftUI

struct AddItemsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: AppStore
    @State private var search = ""
    @State private var batch: [BatchItem] = [
        .init(name: "Avocado", emoji: "", quantity: 2, unit: "pcs"),
        .init(name: "Milk", emoji: "", quantity: 1, unit: "L"),
    ]

    private let suggestions = ["Avocado", "Milk", "Banana", "Onion", "Carrot", "Pepper"]
    private let categories = ["Veggies", "Meat", "Dairy", "Grains", "Spices"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    searchField
                    suggestionsSection
                    batchSection
                    categoriesSection
                    PrimaryButton("Add to Pantry", systemImage: "plus") {
                        store.addBatch(batch)
                        dismiss()
                    }
                }
                .padding(20)
            }
            .background(SkilletTheme.backgroundGradient.ignoresSafeArea())
            .navigationTitle("Add Items")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(SkilletTheme.purpleRich)
                }
            }
        }
    }

    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(SkilletTheme.labelMuted)
            TextField("Search ingredients…", text: $search)
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Suggestions").font(.headline)
            FlowLayout(spacing: 8) {
                ForEach(suggestions, id: \.self) { name in
                    ChipButton(title: name, selected: false) {
                        addFromChip(name)
                    }
                }
            }
        }
    }

    private var batchSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Batch add").font(.headline)
            ForEach($batch) { $item in
                HStack {
                    IngredientImage(name: item.name, size: 30)
                    Text(item.name).font(.subheadline.weight(.medium))
                    Spacer()
                    Stepper("\(formatQty(item.quantity)) \(item.unit)", value: $item.quantity, in: 0...99, step: 0.5)
                        .labelsHidden()
                    Text("\(formatQty(item.quantity))")
                        .font(.caption.monospacedDigit())
                        .frame(width: 36)
                }
                .padding(12)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Browse by category").font(.headline)
            FlowLayout(spacing: 8) {
                ForEach(categories, id: \.self) { cat in
                    ChipButton(title: cat, selected: false) {}
                }
            }
        }
    }

    private func addFromChip(_ name: String) {
        if !batch.contains(where: { $0.name == name }) {
            batch.append(.init(name: name, emoji: "", quantity: 1, unit: "pcs"))
        }
    }

    private func formatQty(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(value)) : String(format: "%.1f", value)
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, frame) in result.frames.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, frames: [CGRect]) {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var frames: [CGRect] = []

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), frames)
    }
}
