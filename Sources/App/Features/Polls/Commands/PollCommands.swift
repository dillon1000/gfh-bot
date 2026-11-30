import DiscordBM

enum PollCommands {
    static func pollOption() -> ApplicationCommand.Option {
        .init(type: .string, name: "poll", description: "Poll", required: true, autocomplete: true)
    }

    static func timeOption(_ name: String, _ description: String) -> ApplicationCommand.Option {
        .init(type: .string, name: name, description: description, required: true, max_length: 60)
    }

    static func sub(_ name: String, _ description: String, _ options: [ApplicationCommand.Option] = []) -> ApplicationCommand.Option {
        .init(type: .subCommand, name: name, description: description, options: [pollOption()] + options)
    }

    static var all: [Payloads.ApplicationCommandCreate] {
        [
            .init(name: "poll-builder", description: "Build a poll", contexts: [.guild]),
            .init(name: "poll-results", description: "Poll results", options: [pollOption()], contexts: [.guild]),
            .init(name: "poll-export", description: "Export votes as CSV", options: [pollOption()], contexts: [.guild]),
            .init(name: "poll-audit", description: "Vote change history", options: [pollOption()], contexts: [.guild]),
            .init(name: "poll-manage", description: "Manage a poll", options: [
                sub("edit", "Edit text or close time"),
                sub("cancel", "Cancel"),
                sub("reopen", "Reopen", [timeOption("close", "Duration or date")]),
                sub("extend", "Extend", [timeOption("by", "Duration or new date")]),
                sub("duplicate", "Copy into builder"),
            ], contexts: [.guild]),
        ]
    }
}
