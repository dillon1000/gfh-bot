import DiscordBM
import Vapor

struct MarketForum {
    let bot: Bot

    func tags(forum: String, names: [String]) async -> [ForumTagSnowflake] {
        guard !names.isEmpty else { return [] }
        do {
            var channel = try await bot.client.getChannel(id: ChannelSnowflake(forum)).decode()
            var plan = ForumTagPlan(existing: Self.tags(of: channel), requested: names)
            let available = channel.available_tags ?? []
            if !plan.missing.isEmpty, available.count + plan.missing.count <= 20 {
                let payload = Payloads.ModifyGuildChannel(available_tags: available.map(Self.partial) + plan.missing.map { .init(name: $0, emoji_name: nil) })
                if let updated = try? await bot.client.updateGuildChannel(id: ChannelSnowflake(forum), payload: payload).decode() {
                    channel = updated
                    plan = ForumTagPlan(existing: Self.tags(of: channel), requested: names)
                }
            }
            return plan.matched.map { ForumTagSnowflake($0) }
        } catch {
            bot.logger.report(error: error)
            return []
        }
    }

    func post(_ market: Market, _ outcomes: [MarketOutcome], forum: String, tags: [ForumTagSnowflake], chart: ChartImage?) async throws -> (thread: String, message: String) {
        let message = Payloads.CreateThreadInForumChannel.ForumMessage(
            allowed_mentions: Payloads.AllowedMentions(parse: []),
            components: MarketView.render(market, outcomes, chart: nil),
            flags: [.isComponentsV2]
        )
        let response = try await bot.client.startThreadInForumOrMediaChannel(
            channelId: ChannelSnowflake(forum),
            payload: .init(name: String(market.question.prefix(100)), message: message, applied_tags: tags.isEmpty ? nil : tags)
        ).decode()
        if let chart {
            do {
                try await bot.edit(response.channel.id, response.message.id, MarketView.render(market, outcomes, chart: chart), files: [chart.file])
            } catch {
                bot.logger.report(error: error)
            }
        }
        return (response.channel.id.rawValue, response.message.id.rawValue)
    }

    func update(thread: String, patch: ThreadPatch) async throws {
        try await bot.client.send(request: .init(to: .updateChannel(channelId: ChannelSnowflake(thread))), payload: patch).guardSuccess()
    }

    func lock(thread: String) async {
        do {
            try await update(thread: thread, patch: ThreadPatch(locked: true))
        } catch {
            bot.logger.report(error: error)
        }
    }

    private static func tags(of channel: DiscordChannel) -> [ForumTagPlan.Tag] {
        (channel.available_tags ?? []).map { ForumTagPlan.Tag(id: $0.id.rawValue, name: $0.name) }
    }

    private static func partial(_ tag: DiscordChannel.ForumTag) -> Payloads.PartialForumTag {
        if let emoji = tag.emoji_id {
            return .init(id: tag.id, name: tag.name, moderated: tag.moderated, emoji_id: emoji)
        }
        return .init(id: tag.id, name: tag.name, moderated: tag.moderated, emoji_name: tag.emoji_name)
    }
}
