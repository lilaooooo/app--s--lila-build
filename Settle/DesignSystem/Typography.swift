import SwiftUI

// SPEC.md section 10. Instrument Serif for headlines, Geist for UI text.
// Both faces are bundled via UIAppFonts in Info.plist. If a face is missing from the
// bundle, SwiftUI falls back to the system font rather than failing.

enum Serif {
    // The bundle has no Instrument Serif yet, and Font.custom would silently fall back to
    // sans. Fall back to the system serif (New York) so headlines keep their character.
    private static func available(_ name: String, _ size: CGFloat) -> Bool {
        UIFont(name: name, size: size) != nil
    }

    static func regular(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        available("InstrumentSerif-Regular", size)
            ? .custom("InstrumentSerif-Regular", size: size, relativeTo: style)
            : .system(size: size, weight: .regular, design: .serif)
    }

    static func italic(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        available("InstrumentSerif-Italic", size)
            ? .custom("InstrumentSerif-Italic", size: size, relativeTo: style)
            : .system(size: size, weight: .regular, design: .serif).italic()
    }
}

enum Sans {
    // Geist isn't bundled yet; Font.custom would fall back to system but lose the weight,
    // flattening every hierarchy level. Use the system font with the intended weight instead.
    private static func font(_ name: String, _ size: CGFloat, _ weight: Font.Weight, _ style: Font.TextStyle) -> Font {
        UIFont(name: name, size: size) != nil
            ? .custom(name, size: size, relativeTo: style)
            : .system(size: size, weight: weight)
    }

    static func regular(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        font("Geist-Regular", size, .regular, style)
    }

    static func medium(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        font("Geist-Medium", size, .medium, style)
    }

    static func semibold(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        font("Geist-SemiBold", size, .semibold, style)
    }
}

extension Font {
    /// Body 15 pt, SPEC.md section 10.
    static let settleBody = Sans.regular(15, relativeTo: .body)
    static let settleBodyMedium = Sans.medium(15, relativeTo: .body)
    /// Secondary 13 pt.
    static let settleSecondary = Sans.regular(13, relativeTo: .footnote)
    static let settleSecondaryMedium = Sans.medium(13, relativeTo: .footnote)
    static let settleLabel = Sans.semibold(13, relativeTo: .footnote)
    static let settleButton = Sans.medium(16, relativeTo: .body)
    static let settleTitle = Sans.semibold(17, relativeTo: .headline)
}

extension View {
    /// Comfortable leading for paragraphs: body copy wants more line spacing than the default.
    func readable() -> some View { lineSpacing(4) }
}

/// A serif headline with one optional italic word, as on A1, A3, A7 and B4.
struct SerifHeadline: View {
    let text: String
    var emphasis: String?
    var size: CGFloat = 34
    var relativeTo: Font.TextStyle = .largeTitle
    var color: Color = .ink

    var body: some View {
        headline
            .lineSpacing(-size * 0.08)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Large type reads loose, so tighten tracking as the size grows.
    private var tracking: CGFloat { -size * 0.015 }

    private var headline: Text {
        guard let emphasis else {
            return Text(text).font(Serif.regular(size, relativeTo: relativeTo)).tracking(tracking)
        }
        return Text(text).font(Serif.regular(size, relativeTo: relativeTo)).tracking(tracking)
            + Text(emphasis).font(Serif.italic(size, relativeTo: relativeTo)).tracking(tracking)
    }
}
