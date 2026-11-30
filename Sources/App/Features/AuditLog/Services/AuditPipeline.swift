import DiscordBM
import Foundation

actor AuditPipeline {
    let bot: Bot
    private var botId: String?

    init(bot: Bot) {
        self.bot = bot
    }

    func handle(_ event: Gateway.Event, receivedAt: Date) async {
        let name = event.auditName
        let payload = AuditPayload.clean(event.auditPayload.map(JSONValue.object(encoding:)) ?? [:])
        let meta = EventMeta(name: name, payload: payload)
        await EventRecorder.shared.record(AuditRow(name: name, meta: meta, payload: payload, receivedAt: receivedAt), db: bot.db, logger: bot.logger)
        if case let .ready(ready) = event.data { botId = ready.user.id.rawValue }
        guard meta.guildId != nil || meta.channelId == nil else { return }

        let configs: [AuditLogConfig]
        do {
            configs = try await AuditConfigs.targets(guildId: meta.guildId, on: bot.db)
        } catch {
            bot.logger.report(error: error)
            return
        }
        let targets = configs.filter {
            !AuditSelfFilter.skip(payload: payload, channelId: meta.channelId, botId: botId, logChannels: $0.channels.all)
        }
        guard !targets.isEmpty else { return }

        let bucket = AuditBucket(name: name)
        let post = AuditEventView.post(title: AuditEventTitle.make(name), bucket: bucket, json: AuditJSON.pretty(payload), occurred: receivedAt)
        for config in targets {
            let channel = bucket == .main ? config.mainChannelId : config.noisyChannelId
            await AuditSenders.shared.sender(for: channel, bot: bot).enqueue(post)
        }
    }
}
