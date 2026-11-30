import DiscordBM
import Fluent
import Foundation

enum CreateMarketCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        let config = try await MarketConfig.requireEnabled(guild, on: ctx.db)
        guard let forum = config.forumChannelID else { throw UserError("Pick a forum.") }
        let question = try data.requireString("question").trimmingCharacters(in: .whitespaces)
        guard !question.isEmpty else { throw UserError("Missing question.") }
        let mode = try data.string("mode").map { raw in
            guard let mode = MarketMode(rawValue: raw) else { throw UserError("Unknown mode.") }
            return mode
        } ?? .single
        let labels = try OutcomeListParser.parse(data.requireString("outcomes"), mode: mode)
        let closes = try CloseDateParser.future(data.requireString("closes"))
        let liquidity = data.double("liquidity") ?? config.defaultLiquidity
        guard liquidity > 0, liquidity <= 1_000_000 else { throw UserError("Bad liquidity.") }
        let style = data.string("style").flatMap(OutcomeButtonStyle.init(rawValue:)) ?? .primary
        let tags = ForumTagPlan.parse(data.string("tags"))

        try await ctx.deferReply()
        let number = (try await Market.query(on: ctx.db).filter(\.$guildID == guild).max(\.$number) ?? 0) + 1
        let market = Market(
            guildID: guild, number: number, question: question, details: data.string("description"), mode: mode,
            liquidity: liquidity, closesAt: closes, creatorID: ctx.userId.rawValue, buttonStyle: style, tags: tags
        )
        let marketID = try market.requireID()
        let outcomes = labels.enumerated().map { MarketOutcome(marketID: marketID, index: $0, state: OutcomeState(label: $1)) }
        try await ctx.db.transaction { tx in
            try await market.create(on: tx)
            for outcome in outcomes { try await outcome.create(on: tx) }
            try await MarketPriceSnapshot.record(marketID, MarketBook(market: market, outcomes: outcomes), on: tx)
        }

        let poster = MarketForum(bot: ctx.bot)
        do {
            let tagIDs = await poster.tags(forum: forum, names: tags)
            let chart = await MarketChartLoader(bot: ctx.bot).image(market, outcomes)
            let post = try await poster.post(market, outcomes, forum: forum, tags: tagIDs, chart: chart)
            market.threadID = post.thread
            market.messageID = post.message
            market.renderedAt = Date()
            try await market.save(on: ctx.db)
        } catch {
            ctx.bot.logger.report(error: error)
            try? await market.delete(on: ctx.db)
            throw UserError("Can't post in forum.")
        }
        var parts: [UIComponent] = [UI.text("Created `#\(number)`.")]
        if let url = MarketListView.link(market) { parts.append(UI.row([UI.link("Open", url)])) }
        try await ctx.reply([UI.container(parts, accent: UI.success)])
    }
}
