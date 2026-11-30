import Foundation

enum AuditJSON {
    static func pretty(_ payload: [String: JSONValue]) -> String {
        encode(.object(payload), [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
    }

    static func compact(_ value: JSONValue) -> String {
        encode(value, [.sortedKeys, .withoutEscapingSlashes])
    }

    static func scalar(_ number: Double) -> String {
        if number.rounded() == number, abs(number) < 9e15 { return String(Int64(number)) }
        return String(number)
    }

    private static func encode(_ value: JSONValue, _ formatting: JSONEncoder.OutputFormatting) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = formatting
        guard let data = try? encoder.encode(value) else { return "{}" }
        return String(decoding: data, as: UTF8.self)
    }
}
