import SwiftUI

/// B2 Scan. Phase 3 wraps VNDocumentCameraViewController.
/// Phase 1: a placeholder with the description.
struct ScanScreen: View {
    var onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 64, weight: .light))
                .foregroundStyle(.olive)
            Text("Scan a letter")
                .font(Serif.regular(30))
                .foregroundStyle(.ink)
            Text("Phase 3 connects VisionKit's document camera here.\nFor now, tap below to use the sample broadcasting fee letter.")
                .font(.settleBody)
                .foregroundStyle(.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
            PrimaryButton(title: "Use sample letter") { onDismiss() }
                .padding(.horizontal, Space.screenEdge)
                .padding(.bottom, 16)
        }
        .background(Color.ground.ignoresSafeArea())
    }
}
