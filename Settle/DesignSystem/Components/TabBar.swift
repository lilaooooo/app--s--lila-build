import SwiftUI

enum AppTab: String, CaseIterable, Identifiable, Hashable {
    case home, deadlines, documents, profile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .documents: "Documents"
        case .deadlines: "Deadlines"
        case .profile: "Profile"
        }
    }

    var icon: String {
        switch self {
        case .home: "house"
        case .documents: "folder"
        case .deadlines: "calendar"
        case .profile: "person"
        }
    }

    var selectedIcon: String {
        switch self {
        case .home: "house.fill"
        case .documents: "folder.fill"
        case .deadlines: "calendar"
        case .profile: "person.fill"
        }
    }
}

/// Tab bar on the `card` token, SPEC.md section 10. The system bar is hidden and this one
/// is overlaid, so each tab keeps its own navigation stack while the look stays on the canvas.
struct TabBar: View {
    @Binding var selection: AppTab
    /// A count badge for Deadlines, nil when there is nothing due.
    var deadlineBadge: Int?

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    selection = tab
                } label: {
                    VStack(spacing: 4) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: selection == tab ? tab.selectedIcon : tab.icon)
                                .font(.system(size: 19, weight: .medium))
                                .frame(width: 28, height: 24)
                                .contentTransition(.symbolEffect(.replace))
                            if tab == .deadlines, let deadlineBadge, deadlineBadge > 0 {
                                Text("\(deadlineBadge)")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(Color.card)
                                    .padding(4)
                                    .background(Color.action, in: .circle)
                                    .offset(x: 8, y: -5)
                            }
                        }
                        Text(tab.title)
                            .font(.system(size: 11, weight: selection == tab ? .semibold : .regular))
                    }
                    .foregroundStyle(selection == tab ? Color.olive : Color.muted)
                    .frame(maxWidth: .infinity, minHeight: Hit.min)
                    .contentShape(.rect)
                    .animation(.easeInOut(duration: 0.2), value: selection)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(selection == tab ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(.top, 8)
        .padding(.horizontal, 4)
        .background(alignment: .top) {
            Color.ground
                .overlay(alignment: .top) { RowDivider() }
                .ignoresSafeArea(edges: .bottom)
        }
    }
}
