import Foundation

struct AuditEntry: Sendable, Equatable {
    var userId: String
    var choices: [Int]
    var other: String?
    var text: String?
    var at: Date
}

enum PollAuditLog {
    static func lines(_ entries: [AuditEntry], choices: [PollChoice], anonymous: Bool) -> [String] {
        var aliases: [String: Int] = [:]
        var previous: [String: Bool] = [:]
        return entries.sorted { $0.at < $1.at }.map { entry in
            let who: String
            if anonymous {
                let alias = aliases[entry.userId] ?? aliases.count + 1
                aliases[entry.userId] = alias
                who = "Voter \(alias)"
            } else {
                who = "<@\(entry.userId)>"
            }
            let verb = previous[entry.userId] == nil ? "voted" : "changed"
            previous[entry.userId] = true
            let when = anonymous ? "" : "<t:\(Int(entry.at.timeIntervalSince1970)):f> "
            return "\(when)\(who) \(verb) → \(summary(entry, choices: choices))"
        }
    }

    static func summary(_ entry: AuditEntry, choices: [PollChoice]) -> String {
        var parts = entry.choices.compactMap { choices.indices.contains($0) ? choices[$0].label : nil }
        if let other = entry.other { parts.append("Other: \(other)") }
        if let text = entry.text { parts.append("“\(text.prefix(80))”") }
        return parts.isEmpty ? "—" : parts.joined(separator: ", ")
    }
}
