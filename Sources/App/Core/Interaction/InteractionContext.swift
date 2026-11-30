import DiscordBM
import Fluent
import NIOConcurrencyHelpers
import Vapor

final class InteractionContext: Sendable {
    enum State { case fresh, deferred, replied }

    let bot: Bot
    let interaction: Interaction
    private let state = NIOLockedValueBox(State.fresh)

    init(bot: Bot, interaction: Interaction) {
        self.bot = bot
        self.interaction = interaction
    }

    var client: any DiscordClient { bot.client }
    var db: any Database { bot.db }
    var user: DiscordUser? { interaction.member?.user ?? interaction.user }
    var userId: UserSnowflake { user?.id ?? UserSnowflake("0") }
    var roles: [RoleSnowflake] { interaction.member?.roles ?? [] }

    func guildId() throws -> GuildSnowflake {
        guard let id = interaction.guild_id else { throw UserError("Server only.") }
        return id
    }

    func channelId() throws -> ChannelSnowflake {
        guard let id = interaction.channel_id ?? interaction.channel?.id else { throw UserError("No channel.") }
        return id
    }

    func require(_ permission: Permission) throws {
        guard let permissions = interaction.member?.permissions else { throw UserError("Server only.") }
        guard permissions.contains(.administrator) || permissions.contains(permission) else { throw UserError("Missing permission.") }
    }

    func has(_ permission: Permission) -> Bool {
        guard let permissions = interaction.member?.permissions else { return false }
        return permissions.contains(.administrator) || permissions.contains(permission)
    }

    func reply(_ message: UIMessage, ephemeral: Bool = true, mentions: Payloads.AllowedMentions = .none) async throws {
        let flags: IntBitField<DiscordChannel.Message.Flag> = ephemeral ? [.isComponentsV2, .ephemeral] : [.isComponentsV2]
        switch state.withLockedValue({ $0 }) {
        case .fresh:
            try await respond(.channelMessageWithSource(.init(allowedMentions: mentions, flags: flags, components: message)))
            state.withLockedValue { $0 = .replied }
        case .deferred:
            try await client.updateOriginalInteractionResponse(
                token: interaction.token,
                payload: .init(flags: [.isComponentsV2], allowed_mentions: mentions, components: message)
            ).guardSuccess()
            state.withLockedValue { $0 = .replied }
        case .replied:
            try await followup(message, ephemeral: ephemeral, mentions: mentions)
        }
    }

    func reply(_ text: String, ephemeral: Bool = true) async throws {
        try await reply([UI.container([UI.text(text)])], ephemeral: ephemeral)
    }

    func fail(_ text: String) async throws {
        try await reply([UI.container([UI.text(text)], accent: UI.danger)], ephemeral: true)
    }

    func deferReply(ephemeral: Bool = true) async throws {
        try await respond(.deferredChannelMessageWithSource(isEphemeral: ephemeral))
        state.withLockedValue { $0 = .deferred }
    }

    func deferUpdate() async throws {
        try await respond(.deferredUpdateMessage())
        state.withLockedValue { $0 = .deferred }
    }

    func update(_ message: UIMessage) async throws {
        if state.withLockedValue({ $0 }) == .fresh {
            try await respond(.updateMessage(.init(flags: [.isComponentsV2], components: message)))
            state.withLockedValue { $0 = .replied }
        } else {
            try await client.updateOriginalInteractionResponse(token: interaction.token, payload: .init(flags: [.isComponentsV2], components: message)).guardSuccess()
        }
    }

    func modal(_ id: CustomID, title: String, _ components: [Interaction.ActionRow]) async throws {
        try await respond(.modal(.init(custom_id: id.raw, title: title, components: components)))
        state.withLockedValue { $0 = .replied }
    }

    func followup(_ message: UIMessage, ephemeral: Bool = true, mentions: Payloads.AllowedMentions = .none) async throws {
        let flags: IntBitField<DiscordChannel.Message.Flag> = ephemeral ? [.isComponentsV2, .ephemeral] : [.isComponentsV2]
        try await client.createFollowupMessage(
            token: interaction.token,
            payload: .init(allowed_mentions: mentions, components: message, flags: flags)
        ).guardSuccess()
    }

    func autocomplete(_ choices: [ApplicationCommand.Option.Choice]) async throws {
        try await respond(.autocompleteResult(.init(choices: Array(choices.prefix(25)))))
    }

    private func respond(_ payload: Payloads.InteractionResponse) async throws {
        try await client.createInteractionResponse(id: interaction.id, token: interaction.token, payload: payload).guardSuccess()
    }
}

extension Payloads.AllowedMentions {
    static let none = Payloads.AllowedMentions(parse: [])
}
