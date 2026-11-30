enum WinnerParser {
    static let noneToken = "none"

    static func parse(_ raw: String, labels: [String]) throws -> Set<Int> {
        let tokens = raw.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        if tokens.count == 1, tokens[0].lowercased() == noneToken { return [] }
        let lowered = labels.map { $0.lowercased() }
        return try Set(tokens.map { token in
            if let index = lowered.firstIndex(of: token.lowercased()) { return index }
            if let number = Int(token), lowered.indices.contains(number - 1) { return number - 1 }
            throw UserError("Unknown outcome: \(token)")
        })
    }

    static func suggestions(_ raw: String, labels: [String]) -> [String] {
        let parts = raw.split(separator: ",", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
        let chosen = parts.dropLast().filter { !$0.isEmpty }
        let partial = (parts.last ?? "").lowercased()
        let taken = Set(chosen.map { $0.lowercased() })
        return labels
            .filter { !taken.contains($0.lowercased()) && (partial.isEmpty || $0.lowercased().contains(partial)) }
            .map { (chosen + [$0]).joined(separator: ", ") }
            .filter { $0.count <= 100 }
    }
}
