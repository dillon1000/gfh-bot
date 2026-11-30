import DiscordBM
import Fluent

enum PauseTradingCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let found = try await MarketLookup.find(data.requireString("market"), guild: ctx.guildId().rawValue, on: ctx.db)
        let marketID = try found.requireID()
        let db = ctx.db
        let status = try await MarketLocks(redis: ctx.bot.redis).with([MarketLocks.market(marketID)]) {
            guard let market = try await Market.find(marketID, on: db) else { throw UserError("Market not found.") }
            market.status = try MarketAccess.toggledPause(market.status)
            market.dirty = true
            try await market.save(on: db)
            return market.status
        }
        await MarketRenderer(bot: ctx.bot).refresh(marketID, force: true)
        try await ctx.reply(status == .paused ? "Paused." : "Resumed.")
    }
}
