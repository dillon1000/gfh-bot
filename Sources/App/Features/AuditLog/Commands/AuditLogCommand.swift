import DiscordBM

enum AuditLogCommand {
    static let channelKinds: [DiscordChannel.Kind] = [.guildText, .guildAnnouncement]

    static var definition: Payloads.ApplicationCommandCreate {
        .init(
            name: "audit-log",
            description: "Server audit log",
            options: [
                .init(type: .subCommand, name: "setup", description: "Set log channels", options: [
                    .init(type: .channel, name: "main", description: "Main log", required: true, channel_types: channelKinds),
                    .init(type: .channel, name: "noisy", description: "Noisy events", required: true, channel_types: channelKinds),
                ]),
                .init(type: .subCommand, name: "disable", description: "Stop logging"),
            ],
            default_member_permissions: [.manageGuild],
            contexts: [.guild]
        )
    }
}
