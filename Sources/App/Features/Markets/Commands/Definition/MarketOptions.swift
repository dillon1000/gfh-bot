import DiscordBM

enum MarketOptions {
    typealias Option = ApplicationCommand.Option

    static func sub(_ name: String, _ description: String, _ options: [Option] = []) -> Option {
        Option(type: .subCommand, name: name, description: description, options: options.isEmpty ? nil : options)
    }

    static func group(_ name: String, _ description: String, _ subcommands: [Option]) -> Option {
        Option(type: .subCommandGroup, name: name, description: description, options: subcommands)
    }

    static func string(_ name: String, _ description: String, required: Bool = false, autocomplete: Bool = false, choices: [String]? = nil, maxLength: Int? = nil) -> Option {
        Option(
            type: .string,
            name: name,
            description: description,
            required: required,
            choices: choices?.map { .init(name: $0, value: .string($0)) },
            max_length: maxLength,
            autocomplete: autocomplete ? true : nil
        )
    }

    static func number(_ name: String, _ description: String, required: Bool = false, min: Double = 0.01) -> Option {
        Option(type: .number, name: name, description: description, required: required, min_value: .double(min))
    }

    static func user(_ name: String, _ description: String, required: Bool = false) -> Option {
        Option(type: .user, name: name, description: description, required: required)
    }

    static func forum(_ name: String, _ description: String, required: Bool = false) -> Option {
        Option(type: .channel, name: name, description: description, required: required, channel_types: [.guildForum])
    }

    static let market = string("market", "Market", required: true, autocomplete: true)
    static let outcome = string("outcome", "Outcome", required: true, autocomplete: true)
    static let mode = string("mode", "Contract mode", choices: MarketMode.allCases.map(\.rawValue))
    static let style = string("style", "Button style", choices: OutcomeButtonStyle.allCases.map(\.rawValue))
    static let tags = string("tags", "Forum tags, comma separated")
    static let closes = string("closes", "Close time: 7d, 12h, 2026-12-31 18:00 (UTC)")
}
