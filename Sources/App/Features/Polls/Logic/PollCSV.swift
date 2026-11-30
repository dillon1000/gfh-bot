import Foundation

struct ExportRow: Sendable, Equatable {
    var userId: String
    var choices: [Int]
    var other: String?
    var text: String?
    var updatedAt: Date
}

enum PollCSV {
    static func escape(_ value: String) -> String {
        var value = value
        if let first = value.first, "=+-@\t\r".contains(first) { value = "'" + value }
        guard value.contains(where: { ",\"\n\r".contains($0) }) else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    static func render(_ rows: [[String]]) -> String {
        rows.map { $0.map(escape).joined(separator: ",") }.joined(separator: "\n") + "\n"
    }

    static func export(choices: [PollChoice], anonymous: Bool, rows: [ExportRow]) -> String {
        let labels = { (row: ExportRow) in row.choices.compactMap { choices.indices.contains($0) ? choices[$0].label : nil }.joined(separator: "; ") }
        if anonymous {
            let body = rows.map { [labels($0), $0.other ?? "", $0.text ?? ""] }.sorted { $0.joined(separator: "\u{1}") < $1.joined(separator: "\u{1}") }
            return render([["choices", "other", "text"]] + body)
        }
        let stamp = ISO8601DateFormatter()
        let body = rows.map { [$0.userId, labels($0), $0.other ?? "", $0.text ?? "", stamp.string(from: $0.updatedAt)] }
        return render([["user_id", "choices", "other", "text", "updated_at"]] + body)
    }
}
