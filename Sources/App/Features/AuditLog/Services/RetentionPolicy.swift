import Foundation

enum RetentionPolicy {
    static func days(_ raw: String?) -> Int? {
        guard let raw, let days = Int(raw.trimmingCharacters(in: .whitespaces)), days > 0 else { return nil }
        return days
    }

    static func cutoff(days: Int, now: Date = Date()) -> Date {
        now.addingTimeInterval(-Double(days) * 86400)
    }
}
