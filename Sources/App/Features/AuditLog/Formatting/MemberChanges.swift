import Foundation

enum MemberChanges {
    static func lines(old: AuditCache.Member?, new: AuditCache.Member, now: Date = Date()) -> [String] {
        guard let old else {
            return new.roles.isEmpty ? [] : ["Roles: " + new.roles.map(AuditText.role).joined(separator: " ")]
        }
        var lines: [String] = []
        if old.nick != new.nick {
            lines.append("Nick: \(old.nick ?? "none") → \(new.nick ?? "none")")
        }
        let roles = AuditText.diff(old.roles, new.roles)
        if !roles.added.isEmpty { lines.append("+ " + roles.added.map(AuditText.role).joined(separator: " ")) }
        if !roles.removed.isEmpty { lines.append("− " + roles.removed.map(AuditText.role).joined(separator: " ")) }
        let wasTimedOut = old.timeoutUntil.map { $0 > now } ?? false
        if let until = new.timeoutUntil, until > now, old.timeoutUntil != until {
            lines.append("Timed out until \(AuditText.time(until))")
        } else if wasTimedOut, new.timeoutUntil.map({ $0 <= now }) ?? true {
            lines.append("Timeout removed")
        }
        return lines
    }
}
