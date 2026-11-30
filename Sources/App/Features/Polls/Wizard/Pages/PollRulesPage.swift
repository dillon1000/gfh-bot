import DiscordBM

enum PollRulesPage {
    static func body(_ config: PollConfig) -> [UIComponent] {
        let quorum = config.quorum.map(String.init) ?? "—"
        let pass = config.threshold.map(PollFormat.percent) ?? "—"
        var options = [UI.option("Top choice", "top", selected: config.thresholdChoice == nil)]
        options += config.choices.prefix(24).enumerated().map { index, choice in
            UI.option(PollFormat.truncate(choice.label, 100), String(index), selected: config.thresholdChoice == index)
        }
        return [
            PollWizardUI.edit("**Quorum** \(quorum)\n**Pass** \(pass)", "rules"),
            PollWizardUI.label("Tied to"),
            UI.row([UI.select(PollWizardUI.id("tchoice"), options)]),
        ]
    }
}
