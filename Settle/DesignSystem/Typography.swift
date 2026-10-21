import SwiftUI

// SPEC.md section 10. Instrument Serif for headlines, Geist for UI text.
// Both faces are bundled via UIAppFonts in Info.plist. If a face is missing from the
// bundle, SwiftUI falls back to the system font rather than failing.

enum Serif {
    static func regular(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom("InstrumentSerif-Regular", size: size, relativeTo: style)
    }

    static func italic(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom("InstrumentSerif-Italic", size: size, relativeTo: style)
    }
}

enum Sans {
    static func regular(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        .custom("Geist-Regular", size: size, relativeTo: style)
    }

    static func medium(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        .custom("Geist-Medium", size: size, relativeTo: style)
    }

    static func semibold(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        .custom("Geist-SemiBold", size: size, relativeTo: style)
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

/// A serif headline with one optional italic word, as on A1, A3, A7 and B4.
struct SerifHeadline: View {
    let text: String
    var emphasis: String?
    var size: CGFloat = 34
    var relativeTo: Font.TextStyle = .largeTitle
    var color: Color = .ink

    var body: some View {
        headline
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var headline: Text {
        guard let emphasis else {
            return Text(text).font(Serif.regular(size, relativeTo: relativeTo))
        }
        return Text(text).font(Serif.regular(size, relativeTo: relativeTo))
            + Text(emphasis).font(Serif.italic(size, relativeTo: relativeTo))
    }
}
