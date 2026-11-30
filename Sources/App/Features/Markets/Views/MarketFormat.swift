import Foundation

enum MarketFormat {
    static func number(_ value: Double) -> String {
        let rounded = (value * 100).rounded() / 100
        let text = String(format: "%.2f", abs(rounded))
        let parts = text.split(separator: ".")
        var whole = String(parts[0])
        var grouped = ""
        while whole.count > 3 {
            grouped = "," + whole.suffix(3) + grouped
            whole = String(whole.dropLast(3))
        }
        let sign = rounded < 0 ? "-" : ""
        return sign + whole + grouped + "." + parts[1]
    }

    static func coins(_ value: Double) -> String { "🪙 " + number(value) }

    static func signed(_ value: Double) -> String {
        let rounded = (value * 100).rounded() / 100
        return (rounded > 0 ? "+" : rounded < 0 ? "-" : "") + coins(abs(rounded))
    }

    static func percent(_ probability: Double) -> String { String(format: "%.1f%%", probability * 100) }

    static func time(_ date: Date, _ style: String = "R") -> String { "<t:\(Int(date.timeIntervalSince1970)):\(style)>" }

    static func bar(_ probability: Double, width: Int = 10) -> String {
        let filled = max(0, min(width, Int((probability * Double(width)).rounded())))
        return String(repeating: "▰", count: filled) + String(repeating: "▱", count: width - filled)
    }
}
