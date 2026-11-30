import DiscordBM

enum StarboardCommand {
    static var payload: Payloads.ApplicationCommandCreate {
        .init(
            name: "starboard",
            description: "Starboard",
            options: [
                .init(type: .subCommand, name: "setup", description: "Configure", options: [
                    .init(type: .channel, name: "channel", description: "Board channel", required: true, channel_types: [.guildText, .guildAnnouncement]),
                    .init(type: .integer, name: "threshold", description: "Reactions needed", required: true, min_value: .int(1), max_value: .int(100)),
                    .init(type: .string, name: "emojis", description: "Up to 5 emojis, or any", max_length: 200),
                ]),
                .init(type: .subCommand, name: "status", description: "Show config"),
                .init(type: .subCommand, name: "disable", description: "Turn off"),
                .init(type: .subCommand, name: "leaderboard", description: "Top stars", options: [
                    .init(type: .string, name: "type", description: "Ranking", required: true, choices: [
                        .init(name: "Posts", value: .string("posts")),
                        .init(name: "Authors", value: .string("authors")),
                        .init(name: "Reactors", value: .string("reactors")),
                    ]),
                ]),
            ],
            contexts: [.guild]
        )
    }
}
