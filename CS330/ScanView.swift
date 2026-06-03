import SwiftUI
#if os(iOS)
import PhotosUI
import VisionKit
#endif

struct ScanView: View {
    @ObservedObject var store: AppStore

    @State private var phase: Phase = .idle
    @State private var recognized: [PantryItem] = []
    @State private var showSample = false

    #if os(iOS)
    @State private var photoItem: PhotosPickerItem?
    @State private var showCamera = false
    #endif

    enum Phase: Equatable {
        case idle, processing, results
    }

    var body: some View {
        ZStack {
            SkilletTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 0) {
                topBar
                Spacer(minLength: 12)
                content
                Spacer(minLength: 12)
                bottomPanel
            }
        }
        .sheet(isPresented: $showSample) {
            sampleSheet
        }
        #if os(iOS)
        .sheet(isPresented: $showCamera) {
            DocumentScanner { image in
                if let image { processImage(image) }
            }
            .ignoresSafeArea()
        }
        .onChange(of: photoItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    processImage(image)
                }
            }
        }
        #endif
    }

    private var topBar: some View {
        HStack {
            Button {
                resetAndClose()
            } label: {
                Image(systemName: "xmark")
                    .foregroundStyle(SkilletTheme.purpleRich)
                    .padding(10)
                    .background(.white)
                    .clipShape(Circle())
                    .shadow(color: SkilletTheme.purple.opacity(0.08), radius: 6, y: 2)
            }
            Spacer()
            Text("Scan Receipt")
                .font(.headline)
                .foregroundStyle(SkilletTheme.purpleDeep)
            Spacer()
            Color.clear.frame(width: 36, height: 36)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .idle:
            scanHero
        case .processing:
            VStack(spacing: 16) {
                ProgressView()
                    .controlSize(.large)
                    .tint(SkilletTheme.purpleRich)
                Text("Reading receipt…")
                    .foregroundStyle(SkilletTheme.labelMuted)
            }
        case .results:
            resultsCard
        }
    }

    /// Friendly empty-state placeholder (NOT the sample receipt) shown before scanning.
    private var scanHero: some View {
        VStack(spacing: 20) {
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8, 8]))
                    .foregroundStyle(SkilletTheme.purpleMedium.opacity(0.6))
                    .frame(width: 230, height: 270)
                VStack(spacing: 14) {
                    Image(systemName: "doc.text.viewfinder")
                        .font(.system(size: 64, weight: .light))
                        .foregroundStyle(SkilletTheme.purpleRich)
                    Text("Point at a receipt")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(SkilletTheme.labelMuted)
                }
            }
            VStack(spacing: 6) {
                Text("Scan your receipt")
                    .font(.title2.bold())
                    .foregroundStyle(SkilletTheme.purpleDeep)
                Text("Snap a photo or choose one, and we'll turn it into pantry items automatically.")
                    .font(.subheadline)
                    .foregroundStyle(SkilletTheme.labelMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
    }

    private var resultsCard: some View {
        SkilletCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(recognized.isEmpty ? "No items recognized" : "Recognized \(recognized.count) items")
                    .font(.headline)
                    .foregroundStyle(SkilletTheme.purpleDeep)
                if recognized.isEmpty {
                    Text("Try the sample receipt or pick a clearer photo.")
                        .font(.subheadline)
                        .foregroundStyle(SkilletTheme.labelMuted)
                } else {
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(recognized) { item in
                                HStack {
                                    IngredientImage(name: item.name, size: 28)
                                    Text(item.name)
                                        .foregroundStyle(SkilletTheme.purpleDeep)
                                    Spacer()
                                    Text("\(formatQty(item.quantity)) \(item.unit)")
                                        .font(.caption)
                                        .foregroundStyle(SkilletTheme.labelMuted)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(SkilletTheme.purplePale)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                        }
                    }
                    .frame(maxHeight: 260)
                }
            }
        }
        .padding(.horizontal, 24)
    }

    @ViewBuilder
    private var bottomPanel: some View {
        VStack(spacing: 12) {
            switch phase {
            case .idle:
                #if os(iOS)
                if VNDocumentCameraViewController.isSupported {
                    PrimaryButton("Scan with Camera", systemImage: "camera.viewfinder") { showCamera = true }
                }
                PhotosPicker(selection: $photoItem, matching: .images) {
                    panelSecondaryLabel("Choose Photo", systemImage: "photo.on.rectangle")
                }
                #endif
                Button {
                    showSample = true
                } label: {
                    Text("Try sample receipt")
                        .font(.caption)
                        .foregroundStyle(SkilletTheme.labelMuted)
                        .underline()
                }
                .padding(.top, 2)
            case .processing:
                EmptyView()
            case .results:
                PrimaryButton("Add to Pantry & Generate", systemImage: "sparkles") {
                    let items = recognized.isEmpty ? store.demoScanItems() : recognized
                    store.confirmScannedItems(items)
                    phase = .idle
                    recognized = []
                    store.showGenerating = true
                }
                Button {
                    phase = .idle
                    recognized = []
                } label: {
                    Text("Rescan")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(SkilletTheme.purpleRich)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
    }

    /// Sheet shown when the user explicitly taps "Try sample receipt".
    private var sampleSheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("This is a built-in demo receipt. We'll run real OCR on it to recognize ingredients.")
                    .font(.subheadline)
                    .foregroundStyle(SkilletTheme.labelMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                SampleReceiptCard()
                PrimaryButton("Scan This Receipt", systemImage: "doc.text.viewfinder") {
                    showSample = false
                    scanSample()
                }
                .padding(.horizontal, 40)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(SkilletTheme.backgroundGradient.ignoresSafeArea())
            .navigationTitle("Sample Receipt")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showSample = false }
                        .foregroundStyle(SkilletTheme.purpleRich)
                }
            }
        }
    }

    private func panelSecondaryLabel(_ title: String, systemImage: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
            Text(title).fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .foregroundStyle(SkilletTheme.purpleRich)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(SkilletTheme.purpleMist, lineWidth: 1)
        }
    }

    private func scanSample() {
        #if os(iOS)
        phase = .processing
        let renderer = ImageRenderer(content: SampleReceiptCard())
        renderer.scale = 3
        if let image = renderer.uiImage {
            processImage(image)
        } else {
            recognized = store.demoScanItems()
            phase = .results
        }
        #else
        recognized = store.demoScanItems()
        phase = .results
        #endif
    }

    #if os(iOS)
    private func processImage(_ image: UIImage) {
        phase = .processing
        Task {
            let items = await ReceiptScanner.scan(image)
            await MainActor.run {
                recognized = items
                phase = .results
            }
        }
    }
    #endif

    private func resetAndClose() {
        phase = .idle
        recognized = []
        store.selectedTab = .home
    }

    private func formatQty(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(value)) : String(format: "%.1f", value)
    }
}

/// A clean, high-contrast receipt used both as the visual mock and as the OCR sample source.
struct SampleReceiptCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("WHOLE FOODS")
                .font(.headline.bold())
            Divider()
            line("Organic Eggs", "$4.99")
            line("Baby Spinach", "$2.49")
            line("Chicken Breast", "$8.99")
            line("Roma Tomatoes", "$3.29")
            line("Jasmine Rice", "$5.49")
            line("Cheddar Cheese", "$4.79")
            Divider()
            line("TOTAL", "$29.04", bold: true)
        }
        .foregroundStyle(.black)
        .padding(22)
        .frame(width: 260)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(radius: 20)
    }

    private func line(_ left: String, _ right: String, bold: Bool = false) -> some View {
        HStack {
            Text(left).font(bold ? .subheadline.bold() : .subheadline)
            Spacer()
            Text(right).font(bold ? .subheadline.bold() : .subheadline)
        }
    }
}
