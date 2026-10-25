import SwiftUI

/// A3 Privacy. Three promises with icons.
struct PrivacyScreen: View {
    var onProtectWithFaceID: () -> Void
    var onNotNow: () -> Void

    private let promises: [(icon: String, title: String, body: String)] = [
        ("iphone", "Stored only on this iPhone",
         "Your letters, documents and personal details never leave this device."),
        ("globe.europe.africa", "Read in the EU, then deleted",
         "Text is read on your phone first. Names and numbers are hidden before anything goes to an EU server. The server deletes everything as soon as your explanation is ready."),
        ("faceid", "You hold the key",
         "Face ID keeps your data locked. Delete Everything wipes it all in one tap."),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 34, weight: .medium))
                    .foregroundStyle(.olive)
                    .frame(width: 64, height: 64)
                    .background(Color.okTint, in: .rect(cornerRadius: 20))
                    .accessibilityHidden(true)
                    .padding(.top, 8)

                SerifHeadline(text: "Your letters stay ", emphasis: "yours.")
                    .padding(.top, -(Space.section - 12))

                Text("We keep everything on your phone, and nobody else gets to read it.")
                    .font(.settleBody)
                    .foregroundStyle(.muted)
                    .readable()
                    .padding(.top, -(Space.section - 10))

                ForEach(Array(promises.enumerated()), id: \.offset) { _, promise in
                    HStack(alignment: .top, spacing: 14) {
                        IconTile(systemName: promise.icon)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(promise.title)
                                .font(.settleBodyMedium)
                                .foregroundStyle(.ink)
                            Text(promise.body)
                                .font(.settleBody)
                                .foregroundStyle(.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }

                FooterNote(
                    text: "Device backups are off by default. iCloud backups are end-to-end encrypted only with Advanced Data Protection turned on.",
                    icon: "icloud.slash"
                )
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
            .padding(.top, Space.top) // space for buttons
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                PrimaryButton(title: "Protect with Face ID", icon: "faceid") {
                    onProtectWithFaceID()
                }
                TextButton(title: "Not now") { onNotNow() }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.vertical, 12)
            .background(Color.ground)
        }
        .background(Color.ground.ignoresSafeArea())
    }
}
