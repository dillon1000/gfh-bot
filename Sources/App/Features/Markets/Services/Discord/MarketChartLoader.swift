import Fluent
import Foundation

struct MarketChartLoader {
    static let filename = "market.png"

    let bot: Bot

    func image(_ market: Market, _ outcomes: [MarketOutcome], now: Date = Date()) async -> ChartImage? {
        do {
            let marketID = try market.requireID()
            let history = try await MarketPriceSnapshot.history(marketID, on: bot.db)
            let trades = try await MarketLedgerEntry.query(on: bot.db)
                .filter(\.$marketID == marketID)
                .filter(\.$kind ~~ [LedgerKind.buy, LedgerKind.sell])
                .count()
            let input = MarketChartInput(market: market, book: MarketBook(market: market, outcomes: outcomes), history: history, trades: trades, now: now)
            return await ChartImage.render(MarketChart.svg(input), filename: Self.filename, alt: "Market chart", logger: bot.logger)
        } catch {
            bot.logger.report(error: error)
            return nil
        }
    }
}
