struct RankEntry: Sendable, Equatable {
    let id: String
    let count: Int
}

enum Ranking {
    static func top(_ ids: [String], limit: Int = 10) -> [RankEntry] {
        var counts: [String: Int] = [:]
        for id in ids { counts[id, default: 0] += 1 }
        return counts
            .map { RankEntry(id: $0.key, count: $0.value) }
            .sorted { $0.count != $1.count ? $0.count > $1.count : $0.id < $1.id }
            .prefix(limit)
            .map { $0 }
    }
}
