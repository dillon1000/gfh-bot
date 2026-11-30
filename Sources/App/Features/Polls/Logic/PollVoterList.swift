struct PollVoterEntry: Sendable, Equatable {
    let userId: String
    let choices: [Int]
    let other: String?
    let text: String?
}

enum PollVoterList {
    static func sections(choices: [PollChoice], entries: [PollVoterEntry], anonymous: Bool) -> [String] {
        var sections = choices.indices.map { index -> String in
            let voters = entries.filter { $0.choices.contains(index) }
            return section(choices[index].label, count: voters.count, lines: anonymous ? [] : voters.map { "<@\($0.userId)>" })
        }
        let others = entries.compactMap { entry in entry.other.map { (entry.userId, $0) } }
        if !others.isEmpty {
            sections.append(section("Other", count: others.count, lines: others.map { answer(user: $0.0, text: $0.1, anonymous: anonymous) }))
        }
        let written = entries.compactMap { entry in entry.text.map { (entry.userId, $0) } }
        if !written.isEmpty {
            sections.append(section("Answers", count: written.count, lines: written.map { answer(user: $0.0, text: $0.1, anonymous: anonymous) }))
        }
        return sections
    }

    private static func section(_ title: String, count: Int, lines: [String]) -> String {
        let head = "**\(PollFormat.truncate(title, 100))** · \(count)"
        guard !lines.isEmpty else { return head }
        return PollFormat.truncate(head + "\n" + lines.joined(separator: separator(for: lines)), 1900)
    }

    private static func separator(for lines: [String]) -> String {
        lines.allSatisfy { $0.hasPrefix("<@") && $0.hasSuffix(">") } ? " " : "\n"
    }

    private static func answer(user: String, text: String, anonymous: Bool) -> String {
        let line = "• \(PollFormat.truncate(text, 200))"
        return anonymous ? line : "\(line) — <@\(user)>"
    }
}
