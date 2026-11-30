import DiscordBM

struct AuditFormatter: Sendable {
    let bot: Bot
    let guildId: String

    var cache: AuditCache { AuditCache(redis: bot.redis) }

    func output(_ event: Gateway.Event) async -> AuditOutput? {
        if let card = await messageCard(event) { return .card(card) }
        if let card = await memberCard(event) { return .card(card) }
        if let card = GuildCards.card(event) { return .card(card) }
        return await noisyLine(event).map(AuditOutput.line)
    }
}
