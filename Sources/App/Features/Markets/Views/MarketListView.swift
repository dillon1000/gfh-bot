import Foundation

struct MarketListItem: Sendable {
    let market: Market
    let outcomes: [MarketOutcome]
}

enum MarketListView {
    static let pageSize = 10
    static let action = "list"

    static func render(_ items: [MarketListItem], page: Int, total: Int) -> UIMessage {
        let pages = max(1, (total + pageSize - 1) / pageSize)
        let body = items.isEmpty ? "None open." : items.map(line).joined(separator: "\n")
        var parts: [UIComponent] = [UI.text("## Markets\n\(body)")]
        if pages > 1 {
            parts.append(UI.row([
                UI.button("Prev", CustomID("market", action, [String(page - 1)]), disabled: page <= 0),
                UI.button("\(page + 1)/\(pages)", CustomID("market", action, ["noop"]), disabled: true),
                UI.button("Next", CustomID("market", action, [String(page + 1)]), disabled: page >= pages - 1),
            ]))
        }
        return [UI.container(parts)]
    }

    static func line(_ item: MarketListItem) -> String {
        let market = item.market
        let book = MarketBook(market: market, outcomes: item.outcomes)
        let title = link(market).map { "[\(market.question)](\($0))" } ?? market.question
        var summary = "\(item.outcomes.count) outcomes"
        if market.mode.pricing == .pooled, let top = book.probabilities.enumerated().max(by: { $0.element < $1.element }) {
            summary = "\(item.outcomes[top.offset].label) \(MarketFormat.percent(top.element))"
        }
        return "`#\(market.number)` \(title)\n-# \(summary) · \(market.status == .open ? MarketFormat.time(market.closesAt) : market.status.label)"
    }

    static func link(_ market: Market) -> String? {
        market.threadID.map { "https://discord.com/channels/\(market.guildID)/\($0)" }
    }
}
