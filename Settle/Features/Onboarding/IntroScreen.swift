import SwiftUI

/// A2 Intro. Three slides with a Skip button.
struct IntroScreen: View {
    var onDone: () -> Void

    @State private var page = 0

    private let slides: [(icon: String, title: String, body: String)] = [
        ("illSnap", "Snap a letter", "Take a photo and Settle reads it for you, in your language."),
        ("illDeadline", "Never miss a deadline", "Settle finds every date and reminds you before it's due."),
        ("illApprove", "You approve every step", "Nothing leaves this iPhone without your OK."),
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                TextButton(title: "Skip") { onDone() }
                    .padding(.trailing, Space.screenEdge)
            }

            TabView(selection: $page) {
                ForEach(Array(slides.enumerated()), id: \.offset) { index, slide in
                    VStack(spacing: 8) {
                        Spacer()
                        Illustration(name: slide.icon, height: 230)
                            .padding(.bottom, 16)
                        Text(slide.title)
                            .font(Serif.regular(30))
                            .foregroundStyle(.ink)
                        Text(slide.body)
                            .font(.settleBody)
                            .foregroundStyle(.muted)
                            .multilineTextAlignment(.center)
                            .readable()
                            .padding(.horizontal, 40)
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            PrimaryButton(title: page < slides.count - 1 ? "Next" : "Continue") {
                if page < slides.count - 1 {
                    withAnimation { page += 1 }
                } else {
                    onDone()
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 16)
        }
        .background(Color.ground.ignoresSafeArea())
        .onAppear {
            UIPageControl.appearance().currentPageIndicatorTintColor = UIColor(red: 0x33 / 255, green: 0x40 / 255, blue: 0x2C / 255, alpha: 1)
            UIPageControl.appearance().pageIndicatorTintColor = UIColor(red: 0xB9 / 255, green: 0xB6 / 255, blue: 0xAA / 255, alpha: 1)
        }
    }
}
