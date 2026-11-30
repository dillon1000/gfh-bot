import Foundation

enum PollWizardSummary {
    static func text(_ config: PollConfig) -> String {
        var lines = ["**\(PollFormat.truncate(config.question, 200))**"]
        var kind = [config.mode.label]
        if config.mode != .freeform { kind.append("\(config.choices.count) choices" + (config.allowOther ? " + Other" : "")) }
        if config.anonymous { kind.append("Anonymous") }
        if config.hideResults { kind.append("Hidden") }
        lines.append(kind.joined(separator: " · "))
        var access: [String] = []
        if !config.allowedRoles.isEmpty { access.append("Voters \(PollFormat.roles(config.allowedRoles))") }
        if !config.blockedRoles.isEmpty { access.append("Blocked \(PollFormat.roles(config.blockedRoles))") }
        if !access.isEmpty { lines.append(access.joined(separator: " · ")) }
        var rules: [String] = []
        if let quorum = config.quorum { rules.append("Quorum \(quorum)") }
        if let threshold = config.threshold {
            let target = config.thresholdChoice.flatMap { config.choices.indices.contains($0) ? config.choices[$0].label : nil } ?? "top"
            rules.append("Pass \(PollFormat.percent(threshold)) \(target)")
        }
        if !rules.isEmpty { lines.append(rules.joined(separator: " · ")) }
        var schedule = ["Closes \(config.close)"]
        if !config.reminders.isEmpty {
            let reminders = config.reminders.map { TimeParser.format(TimeInterval($0)) }.joined(separator: ", ")
            schedule.append("Reminders \(reminders)" + (config.reminderRole.map { " <@&\($0)>" } ?? ""))
        }
        lines.append(schedule.joined(separator: " · "))
        return lines.joined(separator: "\n")
    }
}
