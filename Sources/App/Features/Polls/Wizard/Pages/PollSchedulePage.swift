import DiscordBM
import Foundation

enum PollSchedulePage {
    static func body(_ config: PollConfig, now: Date) -> [UIComponent] {
        let at = (try? PollService.closeDate(config.close, now: now)).map { " · \(PollFormat.time($0, "f"))" } ?? ""
        let reminders = config.reminders.isEmpty ? "—" : config.reminders.map { TimeParser.format(TimeInterval($0)) }.joined(separator: ", ")
        return [
            PollWizardUI.edit("**Close** \(config.close)\(at)\n**Reminders** \(reminders)", "timing"),
            PollWizardUI.label("Ping"),
            UI.row([UI.roleSelect(PollWizardUI.id("rrole"), placeholder: "Role", max: 1, selected: config.reminderRole.map { [RoleSnowflake($0)] } ?? [])]),
        ]
    }
}
