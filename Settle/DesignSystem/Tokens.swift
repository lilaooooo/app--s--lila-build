import SwiftUI

// Design tokens, SPEC.md section 10. Values match the canvas "Settle: Main Screens".
//
// The colors live on `ShapeStyle where Self == Color`, not on `Color`, so that both
// spellings work from one definition: `Color.olive` where a Color is needed, and the
// leading-dot form inside generic modifiers such as `.foregroundStyle(.muted)`.

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

// Palette sourced from the Vestris reference screenshots: deep forest-green brand,
// sage-green success, peach/tan "needs attention", amber "waiting", cream/white surfaces.
extension ShapeStyle where Self == Color {
    /// Screen background.
    static var ground: Color { Color(hex: 0xF6F3E8) }
    /// Cards, sheets, tab bar.
    static var card: Color { Color(hex: 0xFFFFFF) }
    /// Card borders.
    static var cardBorder: Color { Color(hex: 0xE3DFD1) }
    /// Row dividers.
    static var rowDivider: Color { Color(hex: 0xEAE6D8) }
    /// Chips, icon tiles.
    static var chipFill: Color { Color(hex: 0xE6EADB) }
    /// Primary text.
    static var ink: Color { Color(hex: 0x211F1C) }
    /// Secondary text.
    static var muted: Color { Color(hex: 0x6D6B65) }
    /// Primary buttons, welcome screen, success.
    static var olive: Color { Color(hex: 0x33402C) }
    /// Action needed accents.
    static var action: Color { Color(hex: 0xB97A3E) }
    static var actionTint: Color { Color(hex: 0xF3E2C8) }
    static var actionText: Color { Color(hex: 0x8B5A2E) }
    static var okTint: Color { Color(hex: 0xDEE8D4) }
    static var okText: Color { Color(hex: 0x44602F) }
    static var warnTint: Color { Color(hex: 0xF6E8CC) }
    static var warnText: Color { Color(hex: 0x8C6A1E) }
}

enum Radius {
    static let button: CGFloat = 12
    static let card: CGFloat = 20
}

enum Space {
    static let screenEdge: CGFloat = 20
    static let cardPadding: CGFloat = 16
    static let stack: CGFloat = 12
    static let section: CGFloat = 32
    /// Gap between a screen's top edge and its first block.
    static let top: CGFloat = 8
}

/// Minimum touch target, SPEC.md section 10.
enum Hit {
    static let min: CGFloat = 44
    /// Height shared by every full-width button so stacked and side-by-side buttons match.
    static let button: CGFloat = 52
}

/// Two action buttons split exactly in half across the available width. Plain
/// `HStack` + `.frame(maxWidth: .infinity)` only equalizes each button's *growth*,
/// not its final width, so a short label ("Share") and a long one ("Add to pack")
/// still render visibly different sizes.
struct EqualWidthRow<First: View, Second: View>: View {
    var spacing: CGFloat = 12
    @ViewBuilder var first: () -> First
    @ViewBuilder var second: () -> Second

    var body: some View {
        GeometryReader { geo in
            let width = (geo.size.width - spacing) / 2
            HStack(spacing: spacing) {
                first().frame(width: width)
                second().frame(width: width)
            }
        }
        .frame(height: Hit.button)
    }
}

extension View {
    func staggerIn(appeared: Bool, index: Int) -> some View {
        self
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
            .animation(
                .spring(response: 0.4, dampingFraction: 0.85)
                    .delay(Double(index) * 0.08),
                value: appeared
            )
    }
}
