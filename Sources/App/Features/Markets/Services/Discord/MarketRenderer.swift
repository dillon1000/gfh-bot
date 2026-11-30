import DiscordBM
import Fluent
import Vapor

struct MarketRenderer {
    static let throttle: TimeInterval = 5

    let bot: Bot

    func refresh(_ marketID: UUID, force: Bool = false) async {
        do {
            guard let market = try await Market.find(marketID, on: bot.db),
                  let thread = market.threadID, let message = market.messageID else { return }
            if !force, let last = market.renderedAt, Date().timeIntervalSince(last) < Self.throttle { return }
            let outcomes = try await MarketOutcome.forMarket(marketID, on: bot.db)
            try await bot.edit(ChannelSnowflake(thread), MessageSnowflake(message), MarketView.render(market, outcomes))
            market.renderedAt = Date()
            market.dirty = false
            try await market.save(on: bot.db)
        } catch {
            bot.logger.report(error: error)
        }
    }
}
