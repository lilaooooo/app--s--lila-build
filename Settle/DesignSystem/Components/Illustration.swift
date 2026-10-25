import SwiftUI

/// Bundled isometric illustration, cut from the brand illustration sheet.
struct Illustration: View {
    let name: String
    var height: CGFloat = 200

    var body: some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .accessibilityHidden(true)
    }
}
