import SwiftUI

/// B4 Explanation. Office chip, risk chip, headline, deadline, steps, sources.
struct ExplanationScreen: View {
    let letter: Letter
    var onRemindMe: (AnalysisDeadline) -> Void = { _ in }
    var onPrepareReply: () -> Void = {}
    var onSomethingWrong: () -> Void = {}
    var onSetStatus: (LetterStatus) -> Void = { _ in }

    private var analysis: LetterAnalysis? { letter.analysis }
    @State private var appeared = false

    var body: some View {
        ScrollView {
            if let a = analysis {
                VStack(alignment: .leading, spacing: Space.section) {
                    // Office and risk chips
                    HStack(spacing: 8) {
                        StatusChip(title: a.office, kind: .stored)
                        StatusChip(title: a.risk.label, kind: a.risk.chipKind)
                    }
                    .staggerIn(appeared: appeared, index: 0)

                    // Headline
                    SerifHeadline(text: a.headline, size: 28, relativeTo: .title)
                        .staggerIn(appeared: appeared, index: 1)

                    // Deadline
                    if let deadline = a.deadlines.first {
                        Card(fill: a.risk == .info ? .card : .actionTint,
                             border: a.risk == .info ? .cardBorder : .action.opacity(0.3)) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Deadline")
                                    .font(.settleLabel)
                                    .foregroundStyle(.muted)
                                HStack {
                                    Text(deadline.title)
                                        .font(.settleBodyMedium)
                                        .foregroundStyle(.ink)
                                    Spacer()
                                    if let date = deadline.date {
                                        Text(date, style: .date)
                                            .font(.settleBodyMedium)
                                            .foregroundStyle(a.risk == .info ? .ink : .actionText)
                                    }
                                }
                                Text("from the letter: \"\(deadline.evidence)\"")
                                    .font(.settleSecondary)
                                    .foregroundStyle(.muted)
                            }
                        }
                        .accessibilityElement(children: .combine)
                        .staggerIn(appeared: appeared, index: 2)
                    }

                    // Summary
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What it says")
                            .font(.settleLabel)
                            .foregroundStyle(.muted)
                        Text(a.summary)
                            .font(.settleBody)
                            .foregroundStyle(.ink)
                            .readable()
                    }
                    .staggerIn(appeared: appeared, index: 3)

                    // Steps
                    if !a.steps.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("What to do")
                                .font(.settleLabel)
                                .foregroundStyle(.muted)
                            ForEach(Array(a.steps.enumerated()), id: \.offset) { i, step in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("\(i + 1)")
                                        .font(.settleLabel)
                                        .foregroundStyle(.olive)
                                        .frame(width: 20, alignment: .trailing)
                                    Text(step)
                                        .font(.settleBody)
                                        .foregroundStyle(.ink)
                                        .readable()
                                }
                            }
                        }
                        .staggerIn(appeared: appeared, index: 4)
                    }

                    // Sources
                    if let source = a.sources.first {
                        HStack(spacing: 6) {
                            Image(systemName: "link")
                                .font(.system(size: 12))
                            Link(source.title, destination: source.url)
                                .font(.settleSecondary)
                        }
                        .foregroundStyle(.olive)
                    }

                    // Confidence and transparency
                    HStack(spacing: 8) {
                        AIDisclosure(kind: .explained)
                        Text("Confidence \(Int(a.confidence * 100))%")
                            .font(.settleSecondary)
                            .foregroundStyle(.muted)
                    }

                    StatusPicker(status: letter.status, onSet: onSetStatus)

                    TextButton(title: "Something looks wrong?", color: .muted) {
                        onSomethingWrong()
                    }
                }
                .padding(.horizontal, Space.screenEdge)
                .padding(.bottom, 100)
                .padding(.top, Space.top)
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                if let deadline = analysis?.deadlines.first {
                    SecondaryButton(title: "Remind me", icon: "bell") {
                        onRemindMe(deadline)
                    }
                }
                if analysis?.replyOptions.isEmpty == false {
                    PrimaryButton(title: "Prepare reply", icon: "square.and.pencil") {
                        onPrepareReply()
                    }
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.vertical, 12)
            .background(Color.ground)
        }
        .background(Color.ground.ignoresSafeArea())
        .onAppear { withAnimation(.easeOut(duration: 0.4)) { appeared = true } }
    }
}
