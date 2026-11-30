enum OutcomeListParser {
    static let maxLength = 80

    static func parse(_ raw: String, mode: MarketMode, existing: [String] = []) throws -> [String] {
        let labels = raw.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard !labels.isEmpty else { throw UserError("No outcomes.") }
        guard labels.allSatisfy({ $0.count <= maxLength }) else { throw UserError("Outcome too long.") }
        var seen = Set(existing.map { $0.lowercased() })
        for label in labels {
            guard seen.insert(label.lowercased()).inserted else { throw UserError("Duplicate outcome.") }
        }
        let total = existing.count + labels.count
        guard total >= mode.minOutcomes else { throw UserError("Need \(mode.minOutcomes)+ outcomes.") }
        guard total <= MarketMode.maxOutcomes else { throw UserError("Max \(MarketMode.maxOutcomes) outcomes.") }
        return labels
    }
}
