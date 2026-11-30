import DiscordBM
import Fluent

enum AuditSetupCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guildId = try ctx.guildId().rawValue
        let main = try data.string("main") ?? ctx.channelId().rawValue
        let noisy = data.string("noisy") ?? main
        try await ctx.deferReply()
        for channel in Set([main, noisy]) {
            do {
                try await ctx.bot.send(ChannelSnowflake(channel), AuditLogViews.enabled(main: channel == main))
            } catch {
                throw UserError("Can't post in <#\(channel)>.")
            }
        }
        let config = try await AuditLogConfig.query(on: ctx.db).filter(\.$guildId == guildId).first()
            ?? AuditLogConfig(guildId: guildId, mainChannelId: main, noisyChannelId: noisy)
        config.mainChannelId = main
        config.noisyChannelId = noisy
        try await config.save(on: ctx.db)
        await ConfigCache.shared.set(guildId: guildId, config.channels)
        try await ctx.reply("Saved.")
    }
}
