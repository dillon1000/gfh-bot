import DiscordBM
import Fluent

enum ListMarketsCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try await ctx.reply(render(guild: ctx.guildId().rawValue, page: 0, on: ctx.db))
    }

    static func page(_ ctx: InteractionContext, _ id: CustomID) async throws {
        guard let page = id[0].flatMap(Int.init) else { return }
        try await ctx.update(render(guild: ctx.guildId().rawValue, page: max(0, page), on: ctx.db))
    }

    static func render(guild: String, page: Int, on db: any Database) async throws -> UIMessage {
        let base = Market.query(on: db).filter(\.$guildID == guild).filter(\.$status == .open)
        let total = try await base.count()
        let size = MarketListView.pageSize
        let markets = try await Market.query(on: db)
            .filter(\.$guildID == guild)
            .filter(\.$status == .open)
            .sort(\.$closesAt)
            .range((page * size)..<((page + 1) * size))
            .all()
        let ids = markets.compactMap(\.id)
        let outcomes = ids.isEmpty ? [] : try await MarketOutcome.query(on: db).filter(\.$marketID ~~ ids).sort(\.$index).all()
        let grouped = Dictionary(grouping: outcomes, by: \.marketID)
        let items = markets.map { MarketListItem(market: $0, outcomes: $0.id.flatMap { grouped[$0] } ?? []) }
        return MarketListView.render(items, page: page, total: total)
    }
}
