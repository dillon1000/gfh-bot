import DiscordBM
import Fluent

enum AuditDisableCommand {
    static func run(_ ctx: InteractionContext) async throws {
        let guildId = try ctx.guildId().rawValue
        guard let config = try await AuditLogConfig.query(on: ctx.db).filter(\.$guildId == guildId).first() else {
            throw UserError("Not set up.")
        }
        try await config.delete(on: ctx.db)
        await ConfigCache.shared.set(guildId: guildId, nil)
        try await ctx.reply("Disabled.")
    }
}
