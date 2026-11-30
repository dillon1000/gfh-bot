import DiscordBM
import Foundation

enum WizardView {
    static func id(_ action: String) -> CustomID { CustomID("poll", "w", [action]) }

    static func message(_ draft: PollDraft) -> UIMessage {
        var children: [UIComponent] = [UI.text("## Poll builder"), UI.text(summary(draft.config)), UI.separator()]
        children += WizardPages.controls(draft)
        children.append(UI.separator())
        children.append(UI.row([UI.select(id("page"), WizardPage.allCases.map { UI.option($0.label, $0.rawValue, selected: $0 == draft.page) })]))
        children.append(UI.row([
            UI.button("Post", id("post"), style: .success),
            UI.button("Discard", id("discard"), style: .danger),
        ]))
        return [UI.container(children)]
    }

    static func summary(_ config: PollConfig) -> String {
        let onOff = { (value: Bool) in value ? "On" : "Off" }
        let pass = config.threshold.map { threshold in
            let target = config.thresholdChoice.flatMap { config.choices.indices.contains($0) ? config.choices[$0].label : nil } ?? "top"
            return "\(PollFormat.percent(threshold)) \(target)"
        } ?? "—"
        let reminders = config.reminders.isEmpty ? "—" : config.reminders.map { TimeParser.format(TimeInterval($0)) }.joined(separator: ", ")
        return [
            "**Question** \(config.question.isEmpty ? "—" : PollFormat.truncate(config.question, 200))",
            "**Mode** \(config.mode.label) · **Choices** \(config.mode == .freeform ? "—" : String(config.choices.count)) · **Other** \(onOff(config.allowOther))",
            "**Anonymous** \(onOff(config.anonymous)) · **Hidden** \(onOff(config.hideResults)) · **Thread** \(onOff(config.thread))",
            "**Voters** \(PollFormat.roles(config.allowedRoles)) · **Blocked** \(PollFormat.roles(config.blockedRoles))",
            "**Quorum** \(config.quorum.map(String.init) ?? "—") · **Pass** \(pass)",
            "**Close** \(config.close) · **Reminders** \(reminders) · **Ping** \(config.reminderRole.map { "<@&\($0)>" } ?? "—")",
            "**Channel** \(config.channel.map { "<#\($0)>" } ?? "—")",
        ].joined(separator: "\n")
    }
}
