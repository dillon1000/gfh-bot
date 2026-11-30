import DiscordBM
import Fluent

enum StarSetupCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try ctx.require(.manageGuild)
        let guild = try ctx.guildId().rawValue
        let channel = try data.string("channel") ?? ctx.channelId().rawValue
        guard let threshold = data.int("threshold"), (1...100).contains(threshold) else { throw UserError("Bad threshold.") }
        let emojis = try EmojiList.parse(data.string("emojis") ?? "any").map(\.display)
        let config = try await StarConfig.find(guild: guild, on: ctx.db)
            ?? StarConfig(guildId: guild, channelId: channel, threshold: threshold, emojis: emojis)
        config.channelId = channel
        config.threshold = threshold
        config.emojis = emojis
        config.enabled = true
        config.ignored.removeAll { $0 == channel }
        try await config.save(on: ctx.db)
        try await ctx.reply(StarConfigView.render(config, editable: true))
    }
}
