import SwiftUI

/// A7 Success. Summary of choices and likely offices.
struct SuccessScreen: View {
    let profile: UserProfile
    var onScanFirstLetter: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                Illustration(name: "illSuccess", height: 200)
                    .frame(maxWidth: .infinity)

                SerifHeadline(text: "You're all set, ", emphasis: "welcome.", size: 38)
                    .padding(.top, 8)

                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Your setup")
                            .font(.settleLabel)
                            .foregroundStyle(.muted)
                        FlowLayout(spacing: 8) {
                            StatusChip(title: profile.city.isEmpty ? "Berlin" : profile.city, kind: .stored)
                            ForEach(profile.situations.prefix(3)) { s in
                                StatusChip(title: s.label, kind: .info)
                            }
                        }
                    }
                }

                if !profile.likelyOffices.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("These offices are likely to write first")
                            .font(.settleBodyMedium)
                            .foregroundStyle(.ink)

                        ForEach(profile.likelyOffices, id: \.self) { office in
                            HStack(spacing: 10) {
                                Image(systemName: "building.2")
                                    .foregroundStyle(.muted)
                                    .frame(width: 24)
                                Text(office)
                                    .font(.settleBody)
                                    .foregroundStyle(.ink)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
            .padding(.top, Space.top)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Scan your first letter", icon: "camera.viewfinder") {
                onScanFirstLetter()
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.vertical, 12)
            .background(Color.ground)
        }
        .background(Color.ground.ignoresSafeArea())
    }
}
