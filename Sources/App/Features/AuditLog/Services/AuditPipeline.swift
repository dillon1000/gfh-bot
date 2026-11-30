import DiscordBM
import Foundation

struct AuditPipeline: Sendable {
    let bot: Bot

    func handle(_ event: Gateway.Event) async throws {
        let name = event.auditName
        var payload = event.auditPayload.map(JSONValue.object(encoding:)) ?? [:]
        payload.removeValue(forKey: "token")
        let meta = EventMeta(name: name, payload: payload)
        await EventRecorder.shared.record(AuditEvent(name: name, meta: meta, payload: payload, receivedAt: Date()), db: bot.db, logger: bot.logger)

        if case let .ready(ready) = event.data { await BotIdentity.shared.set(ready.user.id.rawValue) }
        guard let guildId = meta.guildId,
              let channels = try await ConfigCache.shared.channels(guildId: guildId, db: bot.db)
        else { return }
        let formatter = AuditFormatter(bot: bot, guildId: guildId)

        switch event.data {
        case let .messageCreate(message) where !channels.all.contains(message.channel_id.rawValue):
            await formatter.remember(message)
            return
        case let .guildCreate(guild):
            await formatter.seed(guild)
            return
        default:
            break
        }

        let route = EventRoute(name: name)
        guard route != .skip else { return }
        let botId = await BotIdentity.shared.id
        guard !SelfFilter.shouldSkip(channelId: meta.channelId, userId: meta.userId, logChannels: channels.all, botId: botId),
              botId == nil || meta.userId != botId,
              let output = await formatter.output(event)
        else { return }

        let target = route == .main ? channels.main : channels.noisy
        switch output {
        case let .card(card): await LogOutbox.shared.post(card, to: target, bot: bot)
        case let .line(line): await LogOutbox.shared.post(line, to: target, bot: bot)
        }
    }
}
