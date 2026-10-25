import SwiftUI

/// Profile tab. Settings, language, reminders, app lock, delete everything.
struct ProfileScreen: View {
    let profile: UserProfile
    var onDeleteEverything: () -> Void = {}

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                // Header
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 12) {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 40))
                                .foregroundStyle(.olive)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(profile.city.isEmpty ? "Your profile" : profile.city)
                                    .font(.settleBodyMedium)
                                    .foregroundStyle(.ink)
                                Text("Arrived \(profile.arrivalMonth.formatted(.dateTime.month(.wide).year()))")
                                    .font(.settleSecondary)
                                    .foregroundStyle(.muted)
                            }
                        }
                    }
                }

                // Settings rows
                VStack(spacing: 0) {
                    settingRow("Explanation language", value: languageName(profile.explanationLanguage), icon: "globe")
                    RowDivider()
                    settingRow("Reminders", value: profile.remindersPush ? "On" : "Off", icon: "bell")
                    RowDivider()
                    settingRow("App lock", value: profile.appLockEnabled ? "Face ID" : "Off", icon: "faceid")
                    RowDivider()
                    settingRow("Lock screen detail", value: profile.lockScreenDetail.label, icon: "lock.rectangle.on.rectangle")
                    RowDivider()
                    settingRow("Device backup", value: profile.includeInDeviceBackup ? "On" : "Off (recommended)", icon: "icloud.slash")
                }

                // Delete everything, SPEC.md P8
                VStack(spacing: 8) {
                    Button { onDeleteEverything() } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete everything")
                        }
                        .font(.settleButton)
                        .foregroundStyle(.action)
                        .frame(maxWidth: .infinity, minHeight: Hit.min)
                        .background(Color.actionTint, in: .rect(cornerRadius: Radius.button))
                    }
                    Text("Removes all letters, documents, and your profile from this iPhone.")
                        .font(.settleSecondary)
                        .foregroundStyle(.muted)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 40)
            .padding(.top, Space.top)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle("Profile")
    }

    private func settingRow(_ title: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.muted)
                .frame(width: 24)
            Text(title)
                .font(.settleBody)
                .foregroundStyle(.ink)
            Spacer()
            Text(value)
                .font(.settleSecondary)
                .foregroundStyle(.muted)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.muted)
        }
        .frame(minHeight: Hit.min)
    }

    private func languageName(_ code: String) -> String {
        let names: [String: String] = [
            "en": "English", "uk": "Українська", "ar": "العربية", "fa": "فارسی",
            "pt-BR": "Português", "es": "Español", "pl": "Polski", "tr": "Türkçe"
        ]
        return names[code] ?? code
    }
}
