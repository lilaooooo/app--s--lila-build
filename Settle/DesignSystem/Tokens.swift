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

extension ShapeStyle where Self == Color {
    /// Screen background.
    static var ground: Color { Color(hex: 0xF2EFE5) }
    /// Cards, sheets, tab bar.
    static var card: Color { Color(hex: 0xFDFBF5) }
    /// Card borders.
    static var cardBorder: Color { Color(hex: 0xE3DCC9) }
    /// Row dividers.
    static var rowDivider: Color { Color(hex: 0xEAE4D5) }
    /// Chips, icon tiles.
    static var chipFill: Color { Color(hex: 0xE6E0CE) }
    /// Primary text.
    static var ink: Color { Color(hex: 0x2B2927) }
    /// Secondary text.
    static var muted: Color { Color(hex: 0x6B6662) }
    /// Primary buttons, welcome screen, success.
    static var olive: Color { Color(hex: 0x62654E) }
    /// Action needed accents.
    static var action: Color { Color(hex: 0xA34A2C) }
    static var actionTint: Color { Color(hex: 0xF1DDD2) }
    static var actionText: Color { Color(hex: 0x8A3B22) }
    static var okTint: Color { Color(hex: 0xE6E7DA) }
    static var okText: Color { Color(hex: 0x4A4D38) }
    static var warnTint: Color { Color(hex: 0xFBEBC8) }
    static var warnText: Color { Color(hex: 0x6B4A00) }
}

enum Radius {
    static let button: CGFloat = 12
    static let card: CGFloat = 20
}

enum Space {
    static let screenEdge: CGFloat = 20
    static let cardPadding: CGFloat = 16
    static let stack: CGFloat = 12
    static let section: CGFloat = 28
}

/// Minimum touch target, SPEC.md section 10.
enum Hit {
    static let min: CGFloat = 44
}
