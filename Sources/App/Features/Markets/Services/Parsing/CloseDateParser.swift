import Foundation

enum CloseDateParser {
    private static let units: [Character: TimeInterval] = ["m": 60, "h": 3600, "d": 86400, "w": 604_800]
    private static let formats = ["yyyy-MM-dd HH:mm", "yyyy-MM-dd'T'HH:mm", "yyyy-MM-dd"]

    static func parse(_ raw: String, now: Date = Date()) -> Date? {
        let text = raw.trimmingCharacters(in: .whitespaces).lowercased()
        guard !text.isEmpty else { return nil }
        if text.hasPrefix("<t:") {
            let digits = text.dropFirst(3).prefix { $0.isNumber }
            return TimeInterval(String(digits)).map(Date.init(timeIntervalSince1970:))
        }
        if let unit = text.last, let seconds = units[unit], let count = Double(text.dropLast().trimmingCharacters(in: .whitespaces)), count > 0 {
            return now.addingTimeInterval(count * seconds)
        }
        if text.allSatisfy(\.isNumber), let unix = TimeInterval(text), unix > 1_000_000_000 {
            return Date(timeIntervalSince1970: unix)
        }
        for format in formats {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(identifier: "UTC")
            formatter.dateFormat = format
            guard let date = formatter.date(from: text.uppercased()) else { continue }
            return format == "yyyy-MM-dd" ? date.addingTimeInterval(86_340) : date
        }
        return nil
    }

    static func future(_ raw: String, now: Date = Date()) throws -> Date {
        guard let date = parse(raw, now: now) else { throw UserError("Bad close date. Try 7d or 2026-12-31 18:00.") }
        guard date > now else { throw UserError("Close date is past.") }
        return date
    }
}
