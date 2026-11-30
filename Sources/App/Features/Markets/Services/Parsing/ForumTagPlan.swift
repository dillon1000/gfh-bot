struct ForumTagPlan: Sendable, Equatable {
    struct Tag: Sendable, Equatable {
        let id: String
        let name: String
    }

    static let maxNameLength = 20
    static let maxApplied = 5

    let matched: [String]
    let missing: [String]

    init(existing: [Tag], requested: [String]) {
        var matched: [String] = []
        var missing: [String] = []
        for name in requested {
            if let tag = existing.first(where: { $0.name.lowercased() == name.lowercased() }) {
                if !matched.contains(tag.id) { matched.append(tag.id) }
            } else if !missing.contains(where: { $0.lowercased() == name.lowercased() }) {
                missing.append(name)
            }
        }
        self.matched = Array(matched.prefix(Self.maxApplied))
        self.missing = missing
    }

    static func parse(_ raw: String?) -> [String] {
        guard let raw else { return [] }
        var seen = Set<String>()
        return raw.split(separator: ",")
            .map { String($0.trimmingCharacters(in: .whitespaces).prefix(maxNameLength)) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
            .prefix(maxApplied)
            .map { $0 }
    }
}
