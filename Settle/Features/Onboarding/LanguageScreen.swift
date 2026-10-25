import SwiftUI

/// A4 Language.
struct LanguageScreen: View {
    @Binding var selectedLanguage: String
    var onContinue: () -> Void

    /// Eight languages, native name first. SPEC.md section 6.
    private let languages: [(code: String, native: String, english: String)] = [
        ("en", "English", "English"),
        ("uk", "Українська", "Ukrainian"),
        ("ar", "العربية", "Arabic"),
        ("fa", "فارسی", "Persian"),
        ("pt-BR", "Português", "Portuguese"),
        ("es", "Español", "Spanish"),
        ("pl", "Polski", "Polish"),
        ("tr", "Türkçe", "Turkish"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                SerifHeadline(text: "What language do you\nthink in?")
                    .padding(.top, 8)

                Text("Settle explains letters in your language. Replies to offices are always in German.")
                    .font(.settleBody)
                    .foregroundStyle(.muted)
                    .readable()
                    .padding(.top, -(Space.section - 10))

                VStack(spacing: 8) {
                    ForEach(languages, id: \.code) { lang in
                        Button {
                            selectedLanguage = lang.code
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lang.native)
                                        .font(.settleBodyMedium)
                                        .foregroundStyle(.ink)
                                    if lang.native != lang.english {
                                        Text(lang.english)
                                            .font(.settleSecondary)
                                            .foregroundStyle(.muted)
                                    }
                                }
                                Spacer()
                                if selectedLanguage == lang.code {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.olive)
                                }
                            }
                            .padding(.horizontal, Space.cardPadding)
                            .frame(minHeight: 72)
                            .background(
                                selectedLanguage == lang.code ? Color.okTint : Color.card,
                                in: .rect(cornerRadius: Radius.button)
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: Radius.button)
                                    .stroke(selectedLanguage == lang.code ? Color.olive : Color.cardBorder, lineWidth: 1)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selectedLanguage == lang.code ? [.isButton, .isSelected] : .isButton)
                    }
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
            .padding(.top, Space.top)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Continue") { onContinue() }
                .padding(.horizontal, Space.screenEdge)
                .padding(.vertical, 12)
                .background(Color.ground)
        }
        .background(Color.ground.ignoresSafeArea())
    }
}
