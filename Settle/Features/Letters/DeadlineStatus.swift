import SwiftUI

/// How close a deadline is. Drives color on the Deadlines calendar and lists.
enum Urgency {
    case overdue, urgent, soon, later, unknown, done

    var tint: Color {
        switch self {
        case .overdue: .action
        case .urgent: .actionTint
        case .soon: .warnTint
        case .later: .okTint
        case .unknown, .done: .chipFill
        }
    }

    var text: Color {
        switch self {
        case .overdue: .card
        case .urgent: .actionText
        case .soon: .warnText
        case .later: .okText
        case .unknown, .done: .muted
        }
    }

    var chipKind: StatusChip.Kind {
        switch self {
        case .overdue, .urgent: .urgent
        case .soon: .warning
        case .later, .done: .ready
        case .unknown: .info
        }
    }
}

extension Deadline {
    var daysAway: Int? {
        guard let dueOn else { return nil }
        let cal = Calendar.current
        return cal.dateComponents([.day], from: cal.startOfDay(for: .now), to: cal.startOfDay(for: dueOn)).day
    }

    var urgency: Urgency {
        if isClosed { return .done }
        guard let days = daysAway else { return .unknown }
        if days < 0 { return .overdue }
        if days <= 3 { return .urgent }
        if days <= 14 { return .soon }
        return .later
    }

    var statusText: String {
        switch urgency {
        case .done: return "Done"
        case .unknown: return "Date not known yet"
        default:
            guard let n = daysAway else { return "" }
            if n < 0 { return "Overdue by \(-n) day\(n == -1 ? "" : "s")" }
            if n == 0 { return "Today" }
            if n == 1 { return "Tomorrow" }
            return "In \(n) days"
        }
    }
}

extension SettleCase {
    /// The one tag that says where this procedure stands.
    var statusChip: (title: String, kind: StatusChip.Kind) {
        if !missingDocuments.isEmpty { return ("\(missingDocuments.count) missing", .missing) }
        if letters.contains(where: { $0.status == .needsAction || $0.status == .new }) { return ("Needs reply", .actionNeeded) }
        if letters.contains(where: { $0.status == .waiting }) { return ("Waiting for the office", .info) }
        if !requiredDocuments.isEmpty { return ("All ready", .ready) }
        return ("All done", .ready)
    }

    var needsAttention: Bool {
        !missingDocuments.isEmpty || letters.contains { $0.status == .needsAction || $0.status == .new }
    }
}
