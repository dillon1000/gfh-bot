import DiscordBM
import Fluent

enum AddOutcomesCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        let found = try await MarketLookup.find(data.requireString("market"), guild: guild, on: ctx.db)
        let marketID = try found.requireID()
        let raw = try data.requireString("outcomes")
        let db = ctx.db
        let added = try await MarketLocks(redis: ctx.bot.redis).with([MarketLocks.market(marketID)]) {
            try await db.transaction { tx in
                guard let market = try await Market.find(marketID, on: tx), !market.status.isSettled else { throw UserError("Market settled.") }
                let outcomes = try await MarketOutcome.forMarket(marketID, on: tx)
                let labels = try OutcomeListParser.parse(raw, mode: market.mode, existing: outcomes.map(\.label))
                var book = MarketBook(market: market, outcomes: outcomes)
                for label in labels { book.addOutcome(label) }
                for index in outcomes.count..<book.outcomes.count {
                    try await MarketOutcome(marketID: marketID, index: index, state: book.outcomes[index]).create(on: tx)
                }
                market.dirty = true
                try await market.save(on: tx)
                try await MarketPriceSnapshot.record(marketID, book, on: tx)
                return labels.count
            }
        }
        await MarketRenderer(bot: ctx.bot).refresh(marketID, force: true)
        try await ctx.reply("Added \(added).")
    }
}
