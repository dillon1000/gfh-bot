import Foundation

enum TimeParser {
    static func resolve(_ raw: String, now: Date) -> Date? {
        let raw = raw.trimmingCharacters(in: .whitespaces)
        if let seconds = duration(raw) { return now.addingTimeInterval(seconds) }
        return timestamp(raw) ?? date(raw)
    }

    static func duration(_ raw: String) -> TimeInterval? {
        let units: [Character: TimeInterval] = ["s": 1, "m": 60, "h": 3600, "d": 86400, "w": 604_800]
        var total: TimeInterval = 0
        var number = ""
        var unit = ""
        var parsed = false
        func flush() -> Bool {
            guard let value = Double(number), let first = unit.first, let multiplier = units[first] else { return false }
            total += value * multiplier
            number = ""
            unit = ""
            parsed = true
            return true
        }
        for char in raw.lowercased() where !char.isWhitespace {
            if char.isNumber {
                if !unit.isEmpty, !flush() { return nil }
                number.append(char)
            } else if char.isLetter, !number.isEmpty {
                unit.append(char)
            } else {
                return nil
            }
        }
        guard !number.isEmpty || !unit.isEmpty, flush(), parsed, total > 0 else { return nil }
        return total
    }

    static func durations(_ raw: String) -> [TimeInterval]? {
        let parts = raw.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        let values = parts.compactMap(duration)
        return values.count == parts.count ? values : nil
    }

    static func timestamp(_ raw: String) -> Date? {
        var body = Substring(raw)
        if body.hasPrefix("<t:"), body.hasSuffix(">") {
            body = body.dropFirst(3).dropLast()
            body = body.split(separator: ":").first ?? body
        }
        guard body.count >= 9, body.allSatisfy(\.isNumber), let seconds = TimeInterval(body) else { return nil }
        return Date(timeIntervalSince1970: seconds)
    }

    static func date(_ raw: String) -> Date? {
        let pattern = try! Regex(#"^(\d{4})-(\d{1,2})-(\d{1,2})(?:[ T](\d{1,2}):(\d{2})(?::(\d{2}))?)?\s*(.*)$"#)
        guard let match = try? pattern.wholeMatch(in: raw) else { return nil }
        func int(_ index: Int) -> Int? { match.output[index].substring.flatMap { Int($0) } }
        guard let year = int(1), let month = int(2), let day = int(3) else { return nil }
        let hour = int(4) ?? 0, minute = int(5) ?? 0, second = int(6) ?? 0
        guard (1...12).contains(month), (1...31).contains(day), (0...23).contains(hour), (0...59).contains(minute), (0...59).contains(second) else { return nil }
        guard let zone = timeZone(String(match.output[7].substring ?? "")) else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let components = DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second)
        guard let date = calendar.date(from: components), calendar.component(.day, from: date) == day else { return nil }
        return date
    }

    static func timeZone(_ raw: String) -> TimeZone? {
        let raw = raw.trimmingCharacters(in: .whitespaces)
        if raw.isEmpty || ["Z", "UTC", "GMT"].contains(raw.uppercased()) { return TimeZone(secondsFromGMT: 0) }
        let offset = try! Regex(#"^(?:UTC|GMT)?([+-])(\d{1,2})(?::?(\d{2}))?$"#).ignoresCase()
        if let match = try? offset.wholeMatch(in: raw) {
            let sign = match.output[1].substring == "-" ? -1 : 1
            let hours = Int(match.output[2].substring ?? "") ?? 0
            let minutes = match.output[3].substring.flatMap { Int($0) } ?? 0
            guard hours <= 14, minutes < 60 else { return nil }
            return TimeZone(secondsFromGMT: sign * (hours * 3600 + minutes * 60))
        }
        return TimeZone(identifier: raw) ?? (raw.count <= 5 ? TimeZone(abbreviation: raw.uppercased()) : nil)
    }

    static func format(_ seconds: TimeInterval) -> String {
        var rest = Int(seconds.rounded())
        var parts: [String] = []
        for (unit, size) in [("w", 604_800), ("d", 86400), ("h", 3600), ("m", 60), ("s", 1)] where rest >= size {
            parts.append("\(rest / size)\(unit)")
            rest %= size
        }
        return parts.isEmpty ? "0s" : parts.joined()
    }

    static func stamp(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.string(from: date)
    }
}
