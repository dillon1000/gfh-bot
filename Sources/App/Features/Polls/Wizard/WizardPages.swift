import DiscordBM

enum WizardPages {
    private static func id(_ action: String) -> CustomID { WizardView.id(action) }

    private static func toggle(_ label: String, _ action: String, _ on: Bool, disabled: Bool = false) -> UIComponent {
        UI.button(label, id(action), style: on ? .success : .secondary, disabled: disabled)
    }

    static func controls(_ draft: PollDraft) -> [UIComponent] {
        let config = draft.config
        let freeform = config.mode == .freeform
        switch draft.page {
        case .basics:
            return [
                UI.row([UI.select(id("mode"), PollMode.allCases.map { UI.option($0.label, $0.rawValue, selected: $0 == config.mode) })]),
                UI.row([
                    UI.button("Text", id("text"), style: .primary),
                    toggle("Anonymous", "anon", config.anonymous),
                    toggle("Hidden", "hide", config.hideResults),
                    toggle("Thread", "thread", config.thread),
                ]),
            ]
        case .choices:
            let list = config.choices.enumerated().map { "\($0.offset + 1). \($0.element.display)" }.joined(separator: "\n")
            return [
                UI.text(freeform ? "-# Freeform has no choices." : (list.isEmpty ? "-# No choices." : list)),
                UI.row([
                    UI.button("Edit", id("choices"), style: .primary, disabled: freeform),
                    toggle("Other", "other", config.allowOther, disabled: freeform),
                ]),
            ]
        case .access:
            return [
                UI.text("-# Allowed"),
                UI.row([UI.roleSelect(id("allow"), placeholder: "Anyone", selected: config.allowedRoles.map { RoleSnowflake($0) })]),
                UI.text("-# Blocked"),
                UI.row([UI.roleSelect(id("block"), placeholder: "None", selected: config.blockedRoles.map { RoleSnowflake($0) })]),
            ]
        case .rules:
            var options = [UI.option("Top choice", "top", selected: config.thresholdChoice == nil)]
            options += config.choices.prefix(24).enumerated().map { index, choice in
                UI.option(PollFormat.truncate(choice.label, 100), String(index), selected: config.thresholdChoice == index)
            }
            return [
                UI.row([UI.button("Set", id("rules"), style: .primary)]),
                UI.row([UI.select(id("tchoice"), options, placeholder: "Pass choice", disabled: freeform)]),
            ]
        case .timing:
            return [
                UI.row([UI.button("Set", id("timing"), style: .primary)]),
                UI.text("-# Reminder ping"),
                UI.row([UI.roleSelect(id("rrole"), placeholder: "Role", max: 1, selected: config.reminderRole.map { [RoleSnowflake($0)] } ?? [])]),
            ]
        case .post:
            return [
                UI.row([UI.channelSelect(id("chan"), types: [.guildText, .guildAnnouncement], placeholder: "Channel", selected: config.channel.map { [ChannelSnowflake($0)] } ?? [])]),
            ]
        }
    }
}
