struct StarVote: Sendable, Equatable {
    let emoji: String
    let user: String
}

struct StarTally: Sendable, Equatable {
    let emoji: String
    let count: Int
}

enum StarScore {
    static func best(_ votes: [StarVote], tracked: Set<String>) -> StarTally? {
        var users: [String: Set<String>] = [:]
        for vote in votes where tracked.isEmpty || tracked.contains(vote.emoji) {
            users[vote.emoji, default: []].insert(vote.user)
        }
        return users
            .map { StarTally(emoji: $0.key, count: $0.value.count) }
            .max { $0.count != $1.count ? $0.count < $1.count : $0.emoji > $1.emoji }
    }

    static func listed(count: Int, threshold: Int, deleted: Bool) -> Bool {
        !deleted && count >= threshold
    }
}
