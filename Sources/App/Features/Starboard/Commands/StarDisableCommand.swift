import DiscordBM
import Fluent

enum StarDisableCommand {
    static func run(_ ctx: InteractionContext) async throws {
        try ctx.require(.manageGuild)
        guard let config = try await StarConfig.find(guild: ctx.guildId().rawValue, on: ctx.db) else { throw UserError("Not set up.") }
        config.enabled = false
        try await config.save(on: ctx.db)
        try await ctx.reply("Disabled.")
    }
}
