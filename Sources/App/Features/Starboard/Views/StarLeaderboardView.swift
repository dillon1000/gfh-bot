enum StarLeaderboardView {
    static func posts(_ posts: [StarPost], jump: (StarPost) -> String) -> UIMessage {
        render("Top posts", posts.enumerated().map { index, post in
            "\(index + 1). \(post.emoji) **\(post.count)** · <@\(post.authorId)> · [Jump](\(jump(post)))"
        })
    }

    static func people(_ title: String, _ entries: [RankEntry]) -> UIMessage {
        render(title, entries.enumerated().map { index, entry in
            "\(index + 1). <@\(entry.id)> · **\(entry.count)**"
        })
    }

    private static func render(_ title: String, _ lines: [String]) -> UIMessage {
        let body = lines.isEmpty ? "None yet." : lines.joined(separator: "\n")
        return [UI.container([UI.text("### \(title)\n\(body)")], accent: StarCard.gold)]
    }
}
