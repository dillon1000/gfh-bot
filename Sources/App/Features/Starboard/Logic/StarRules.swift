struct StarRules: Sendable {
    let board: String
    let ignored: Set<String>
    let tracked: Set<String>

    func watches(channel: String) -> Bool {
        channel != board && !ignored.contains(channel)
    }

    func tracks(emoji: String) -> Bool {
        tracked.isEmpty || tracked.contains(emoji)
    }

    static func counts(reactor: String, author: String, isBot: Bool) -> Bool {
        !isBot && reactor != author
    }
}
