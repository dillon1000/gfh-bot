import DiscordBM

enum TradeModalView {
    static let action = "tm"

    static func choices(_ mode: MarketMode) -> [(label: String, value: String)] {
        mode.sides.flatMap { side in
            [TradeAction.buy, .sell].map { action in
                let verb = action == .buy ? "Buy" : "Sell"
                let label = mode.sides.count > 1 ? "\(verb) \(side.label)" : verb
                return (label, "\(action.rawValue)-\(side.rawValue)")
            }
        }
    }

    static func parse(choice: String) -> (TradeAction, ShareSide)? {
        let parts = choice.split(separator: "-").map(String.init)
        guard parts.count == 2, let action = TradeAction(rawValue: parts[0]), let side = ShareSide(rawValue: parts[1]) else { return nil }
        return (action, side)
    }

    static func components(_ mode: MarketMode) -> [Interaction.ActionRow] {
        [
            UI.selectInput("Action", "action", choices(mode).enumerated().map { UI.option($1.label, $1.value, selected: $0 == 0) }),
            UI.input("Amount", "amount", placeholder: "10"),
            UI.selectInput("Unit", "unit", [UI.option("Coins", TradeUnit.coins.rawValue, selected: true), UI.option("Shares", TradeUnit.shares.rawValue)]),
        ]
    }

    static func receipt(_ result: TradeResult) -> UIMessage {
        let verb = result.request.action == .buy ? "Bought" : "Sold"
        let side = result.mode.sides.count > 1 ? " \(result.request.side.label)" : ""
        let text = """
        \(verb) **\(MarketFormat.number(result.quote.shares))** \(result.label)\(side) · \(MarketFormat.coins(result.quote.cash))
        -# Now \(MarketFormat.percent(result.quote.probability)) · Balance \(MarketFormat.coins(result.balance))
        """
        return [UI.container([UI.text(text)], accent: UI.success)]
    }
}
