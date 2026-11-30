import DiscordBM

enum PollVoteControls {
    static let other = "other"

    static func controls(_ poll: Poll) -> [UIComponent] {
        guard let id = poll.id?.uuidString else { return [] }
        switch poll.mode {
        case .freeform:
            return [UI.row([UI.button("Answer", CustomID("poll", "f", [id]), style: .primary)])]
        case .single where poll.choices.count + (poll.allowOther ? 1 : 0) <= 10:
            var buttons = poll.choices.enumerated().map { index, choice in
                UI.button(PollFormat.truncate(choice.label, 80), CustomID("poll", "b", [id, String(index)]), style: .primary, emoji: Emoji.parse(choice.emoji))
            }
            if poll.allowOther { buttons.append(UI.button("Other", CustomID("poll", "o", [id]))) }
            return stride(from: 0, to: buttons.count, by: 5).map { UI.row(Array(buttons[$0..<min($0 + 5, buttons.count)])) }
        case .single, .multi:
            var options = poll.choices.enumerated().map { index, choice in
                UI.option(PollFormat.truncate(choice.label, 100), String(index), emoji: Emoji.parse(choice.emoji))
            }
            if poll.allowOther { options.append(UI.option("Other", other)) }
            let max = poll.mode == .multi ? options.count : 1
            return [UI.row([UI.select(CustomID("poll", "s", [id]), options, placeholder: "Vote", min: 1, max: max)])]
        }
    }
}
