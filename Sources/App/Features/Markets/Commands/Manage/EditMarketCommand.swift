import DiscordBM
import Fluent

enum EditMarketCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        let market = try await MarketLookup.find(data.requireString("market"), guild: guild, on: ctx.db)
        guard !market.status.isSettled else { throw UserError("Market settled.") }
        var patch = ThreadPatch()
        var changed = false
        if let question = data.string("question")?.trimmingCharacters(in: .whitespaces), !question.isEmpty {
            market.question = question
            patch.name = String(question.prefix(100))
            changed = true
        }
        if let details = data.string("description") {
            market.details = details == "-" ? nil : details
            changed = true
        }
        if let raw = data.string("closes") {
            market.closesAt = try CloseDateParser.future(raw)
            if market.status == .closed { market.status = .open }
            changed = true
        }
        if let raw = data.string("style") {
            guard let style = OutcomeButtonStyle(rawValue: raw) else { throw UserError("Unknown style.") }
            market.buttonStyle = style
            changed = true
        }
        let tags = data.string("tags").map(ForumTagPlan.parse)
        guard changed || tags != nil else { throw UserError("Nothing to change.") }

        try await ctx.deferReply()
        if let tags {
            market.tags = tags
            if let forum = try await MarketConfig.forGuild(guild, on: ctx.db)?.forumChannelID {
                patch.applied_tags = await MarketForum(bot: ctx.bot).tags(forum: forum, names: tags)
            }
        }
        try await market.save(on: ctx.db)
        if let thread = market.threadID, patch.name != nil || patch.applied_tags != nil {
            do {
                try await MarketForum(bot: ctx.bot).update(thread: thread, patch: patch)
            } catch {
                ctx.bot.logger.report(error: error)
            }
        }
        await MarketRenderer(bot: ctx.bot).refresh(try market.requireID(), force: true)
        try await ctx.reply("Saved.")
    }
}
