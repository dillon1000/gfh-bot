enum PortfolioView {
    static func render(user: String, balance: Double, holdings: [MarketHolding]) -> UIMessage {
        let value = holdings.reduce(0) { $0 + $1.value }
        let lines = holdings.sorted { $0.value > $1.value }.prefix(20).map { holding in
            let side = holding.market.mode.sides.count > 1 ? " \(holding.position.side.label)" : ""
            return "`#\(holding.market.number)` **\(holding.outcome.label)**\(side) · \(MarketFormat.number(holding.position.shares)) sh\n-# \(MarketFormat.coins(holding.value)) · cost \(MarketFormat.number(holding.position.cost)) · \(MarketFormat.percent(holding.price))"
        }
        let header = """
        ## Portfolio
        <@\(user)>
        Balance **\(MarketFormat.coins(balance))** · Positions **\(MarketFormat.coins(value))** · Net **\(MarketFormat.coins(balance + value))**
        """
        var parts: [UIComponent] = [UI.text(header)]
        if !lines.isEmpty {
            parts.append(UI.separator())
            parts.append(UI.text(lines.joined(separator: "\n")))
        }
        return [UI.container(parts)]
    }
}
