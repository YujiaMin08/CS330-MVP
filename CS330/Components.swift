import SwiftUI

struct SkilletCard<Content: View>: View {
    var content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: SkilletTheme.purple.opacity(0.08), radius: 12, y: 4)
    }
}

struct PrimaryButton: View {
    let title: String
    let systemImage: String?
    var action: () -> Void

    init(_ title: String, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(.white)
            .background(SkilletTheme.ctaGradient)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct StatPill: View {
    let value: String
    let label: String
    let systemImage: String
    var action: (() -> Void)?

    var body: some View {
        if let action {
            Button(action: action) { content }
                .buttonStyle(.plain)
        } else {
            content
        }
    }

    private var content: some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(SkilletTheme.purpleRich)
            Text(value)
                .font(.headline)
                .foregroundStyle(SkilletTheme.purpleRich)
            Text(label)
                .font(.caption)
                .foregroundStyle(SkilletTheme.labelMuted)
            if action != nil {
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(SkilletTheme.purpleMedium)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(SkilletTheme.purplePale)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct ChipButton: View {
    let title: String
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundStyle(selected ? .white : SkilletTheme.purpleRich)
                .background(selected ? SkilletTheme.purpleRich : SkilletTheme.purpleMist)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct SkilletTabBar: View {
    @ObservedObject var store: AppStore

    var body: some View {
        HStack {
            tabButton(.home, systemImage: "house", label: "Home")
            tabButton(.scan, systemImage: "viewfinder", label: "Scan")
            tabButton(.recipes, systemImage: "fork.knife", label: "Recipes")
            tabButton(.profile, systemImage: "person", label: "Profile")
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(.white)
        .overlay(alignment: .top) {
            Divider()
        }
    }

    private func tabButton(_ tab: AppTab, systemImage: String, label: String) -> some View {
        let active = store.selectedTab == tab
        return Button {
            store.selectedTab = tab
        } label: {
            VStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(active ? .white : SkilletTheme.labelMuted)
                    .frame(width: 46, height: 34)
                    .background(active ? SkilletTheme.purpleRich : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                Text(label)
                    .font(.caption2.weight(active ? .semibold : .regular))
                    .foregroundStyle(active ? SkilletTheme.purpleRich : SkilletTheme.labelMuted)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

struct ScreenShell<Content: View>: View {
    var hideTabBar: Bool = false
    @ObservedObject var store: AppStore
    var content: Content

    init(store: AppStore, hideTabBar: Bool = false, @ViewBuilder content: () -> Content) {
        self.store = store
        self.hideTabBar = hideTabBar
        self.content = content()
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            SkilletTheme.backgroundGradient.ignoresSafeArea()
            content
            if !hideTabBar {
                SkilletTabBar(store: store)
            }
        }
    }
}
