import DiscordBM
import Foundation

enum MarketView {
    static let tradeAction = "t"
    static let buttonsPerRow = 5

    static func render(_ market: Market, _ outcomes: [MarketOutcome], chart: ChartImage? = nil) -> UIMessage {
        let book = MarketBook(market: market, outcomes: outcomes)
        var parts: [UIComponent] = [UI.text("## \(market.question)")]
        if let details = market.details { parts.append(UI.text(details)) }
        parts.append(UI.text(meta(market)))
        if let chart { parts.append(chart.component) }
        parts.append(UI.separator())
        parts.append(UI.text(lines(book)))
        if !market.status.isSettled {
            parts.append(UI.separator())
            parts += buttons(market, outcomes)
        }
        return [UI.container(parts, accent: accent(market.status))]
    }

    static func meta(_ market: Market) -> String {
        var items = ["`#\(market.number)`", market.mode.label, "Vol \(MarketFormat.coins(market.volume))"]
        switch market.status {
        case .open: items.append("Closes \(MarketFormat.time(market.closesAt))")
        case .paused: items.append("Paused")
        case .closed: items.append("Closed \(MarketFormat.time(market.closesAt))")
        case .resolved: items.append("Resolved")
        case .cancelled: items.append("Cancelled")
        }
        return "-# " + items.joined(separator: " · ")
    }

    static func lines(_ book: MarketBook) -> String {
        book.outcomes.indices.map { index in
            let outcome = book.outcomes[index]
            let p = book.probability(index)
            let mark = outcome.result.map { $0 == .yes ? "✅ " : "❌ " } ?? ""
            let suffix = book.mode.pricing == .perOutcome && outcome.result == nil ? " yes" : ""
            return "\(mark)**\(outcome.label)**\n`\(MarketFormat.bar(p))` \(MarketFormat.percent(p))\(suffix)"
        }.joined(separator: "\n")
    }

    static func buttons(_ market: Market, _ outcomes: [MarketOutcome]) -> [UIComponent] {
        let open = market.status == .open
        let all = outcomes.enumerated().map { index, outcome in
            UI.button(
                String(outcome.label.prefix(80)),
                CustomID("market", tradeAction, [market.id?.uuidString ?? "", String(index)]),
                style: market.buttonStyle.discord,
                disabled: !open || outcome.result != nil
            )
        }
        return stride(from: 0, to: all.count, by: buttonsPerRow).map { UI.row(Array(all[$0..<min($0 + buttonsPerRow, all.count)])) }
    }

    static func accent(_ status: MarketStatus) -> DiscordColor {
        switch status {
        case .open: UI.accent
        case .paused, .closed: UI.warning
        case .resolved: UI.success
        case .cancelled: UI.danger
        }
    }
}
