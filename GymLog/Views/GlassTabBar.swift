import SwiftUI

// MARK: - Tabs
/// The five tabs of the app. Using an enum instead of numbers makes the code self-explaining.
enum AppTab: String, CaseIterable, Identifiable {
    case home, library, records, history, settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .library: return "Library"
        case .records: return "Records"
        case .history: return "History"
        case .settings: return "Settings"
        }
    }

    /// Outline icon (not selected) and filled icon (selected).
    var icon: String {
        switch self {
        case .home: return "house"
        case .library: return "books.vertical"
        case .records: return "trophy"
        case .history: return "clock.arrow.circlepath"
        case .settings: return "gearshape"
        }
    }

    var selectedIcon: String {
        switch self {
        case .home: return "house.fill"
        case .library: return "books.vertical.fill"
        case .records: return "trophy.fill"
        case .history: return "clock.arrow.circlepath"   // this symbol has no filled version
        case .settings: return "gearshape.fill"
        }
    }
}

// MARK: - Liquid Glass background
extension View {
    /// Real Liquid Glass on iOS 26+ (needs Xcode 26), and a frosted-material look on older iOS.
    @ViewBuilder
    func glassCapsuleBackground() -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.interactive(), in: Capsule())
        } else {
            self.frostedCapsuleBackground()
        }
        #else
        self.frostedCapsuleBackground()
        #endif
    }

    /// Fallback for iOS 17-25: blurred material, thin light border, soft shadow.
    private func frostedCapsuleBackground() -> some View {
        self
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 0.8))
            .shadow(color: .black.opacity(0.15), radius: 12, y: 4)
    }
}

// MARK: - Floating tab bar
/// A floating, glass-style tab bar with a sliding highlight capsule behind the selected tab.
struct GlassTabBar: View {
    @Binding var selection: AppTab            // @Binding: the parent owns the selected tab
    @Namespace private var highlight          // lets the highlight "slide" between tabs

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        selection = tab
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: selection == tab ? tab.selectedIcon : tab.icon)
                            .font(.system(size: 20, weight: .semibold))
                        Text(tab.title)
                            .font(.caption2.weight(.medium))
                    }
                    .foregroundStyle(selection == tab ? AppTheme.accent : Color.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background {
                        if selection == tab {
                            Capsule()
                                .fill(Color.primary.opacity(0.12))
                                .matchedGeometryEffect(id: "highlight", in: highlight)
                        }
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(selection == tab ? .isSelected : [])
            }
        }
        .padding(6)
        .glassCapsuleBackground()
        .sensoryFeedback(.selection, trigger: selection)
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
    }
}
