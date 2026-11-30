import Fluent
import Foundation

enum MarketTicker {
    static let batch = 25

    static func run(_ bot: Bot) async throws {
        let now = Date()
        let due = try await Market.query(on: bot.db)
            .filter(\.$status ~~ [MarketStatus.open, MarketStatus.paused])
            .filter(\.$closesAt <= now)
            .all()
        for market in due {
            market.status = .closed
            market.dirty = true
            try await market.save(on: bot.db)
        }
        let stale = now.addingTimeInterval(-MarketRenderer.throttle)
        let dirty = try await Market.query(on: bot.db)
            .filter(\.$dirty == true)
            .group(.or) { $0.filter(\.$renderedAt == nil).filter(\.$renderedAt <= stale) }
            .limit(batch)
            .all()
        for market in dirty {
            guard let id = market.id else { continue }
            await MarketRenderer(bot: bot).refresh(id, force: true)
        }
    }
}
