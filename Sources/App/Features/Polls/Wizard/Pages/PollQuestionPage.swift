import DiscordBM

enum PollQuestionPage {
    static func body(_ config: PollConfig) -> [UIComponent] {
        var question = config.question.isEmpty ? "**Question**\n-# None" : "**\(PollFormat.truncate(config.question, 300))**"
        if let details = config.details { question += "\n\(PollFormat.truncate(details, 500))" }
        var children = [PollWizardUI.edit(question, "text")]
        guard config.mode != .freeform else { return children }
        let list = config.choices.isEmpty
            ? "-# None"
            : config.choices.enumerated().map { "\($0.offset + 1). \($0.element.display)" }.joined(separator: "\n")
        children.append(PollWizardUI.edit("**Choices**\n\(list)", "choices"))
        children.append(PollWizardUI.toggle("Other", "Write-in choice.", "other", config.allowOther))
        return children
    }
}
