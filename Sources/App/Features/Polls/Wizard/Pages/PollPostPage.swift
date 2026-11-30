import DiscordBM

enum PollPostPage {
    static func body(_ config: PollConfig) -> [UIComponent] {
        [
            PollWizardUI.label("Channel"),
            UI.row([UI.channelSelect(
                PollWizardUI.id("chan"),
                types: [.guildText, .guildAnnouncement],
                placeholder: "Channel",
                min: 1,
                selected: config.channel.map { [ChannelSnowflake($0)] } ?? []
            )]),
            PollWizardUI.toggle("Thread", "Open a discussion.", "thread", config.thread),
            UI.separator(),
            UI.text(PollWizardSummary.text(config)),
        ]
    }
}
