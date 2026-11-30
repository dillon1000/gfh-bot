import Foundation

enum ChartDates {
    static func format(_ date: Date, _ pattern: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = pattern
        return formatter.string(from: date)
    }

    static func day(_ date: Date) -> String { format(date, "MMM d") }

    static func generated(_ date: Date) -> String { "Generated " + format(date, "MMM d, h:mm a") + " UTC" }

    static func axis(_ date: Date, span: TimeInterval) -> String {
        if span <= 2 * 3600 { return format(date, "h:mm a") }
        if span <= 36 * 3600 { return format(date, "h a") }
        if span <= 4 * 86400 { return format(date, "MMM d, h a") }
        return day(date)
    }
}
