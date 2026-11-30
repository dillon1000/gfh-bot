import Foundation

enum AuditText {
    static func user(_ id: String?) -> String {
        guard let id else { return "Unknown" }
        return "<@\(id)>"
    }

    static func channel(_ id: String?) -> String {
        guard let id else { return "Unknown" }
        return "<#\(id)>"
    }

    static func role(_ id: String) -> String { "<@&\(id)>" }

    static func time(_ date: Date) -> String { "<t:\(Int(date.timeIntervalSince1970)):R>" }

    static func created(_ snowflake: String) -> Date {
        let ms = (UInt64(snowflake) ?? 0) >> 22
        return Date(timeIntervalSince1970: Double(ms + 1_420_070_400_000) / 1000)
    }

    static func truncate(_ text: String, _ limit: Int) -> String {
        text.count <= limit ? text : String(text.prefix(limit - 1)) + "…"
    }

    static func quote(_ text: String, limit: Int = 180) -> String {
        let body = text.isEmpty ? "*empty*" : truncate(text, limit)
        return body.split(separator: "\n", omittingEmptySubsequences: false).map { "> \($0)" }.joined(separator: "\n")
    }

    static func diff(_ old: [String], _ new: [String]) -> (added: [String], removed: [String]) {
        let oldSet = Set(old)
        let newSet = Set(new)
        return (new.filter { !oldSet.contains($0) }, old.filter { !newSet.contains($0) })
    }
}
