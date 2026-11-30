import DiscordBM
import Fluent

enum AuditSetupCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guildId = try ctx.guildId().rawValue
        let main = try data.requireString("main")
        let noisy = try data.requireString("noisy")
        guard main != noisy else { throw UserError("Pick two channels.") }
        try await ctx.deferReply()
        for channel in [main, noisy] {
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
