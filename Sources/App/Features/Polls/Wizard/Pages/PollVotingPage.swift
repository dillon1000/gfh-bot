import DiscordBM

enum PollVotingPage {
    static func body(_ config: PollConfig) -> [UIComponent] {
        [
            PollWizardUI.toggle("Anonymous", "Hide who voted.", "anon", config.anonymous),
            PollWizardUI.toggle("Hidden", "Results after close.", "hide", config.hideResults),
            PollWizardUI.label("Allowed"),
            UI.row([UI.roleSelect(PollWizardUI.id("allow"), placeholder: "Anyone", selected: config.allowedRoles.map { RoleSnowflake($0) })]),
            PollWizardUI.label("Blocked"),
            UI.row([UI.roleSelect(PollWizardUI.id("block"), placeholder: "None", selected: config.blockedRoles.map { RoleSnowflake($0) })]),
        ]
    }
}
