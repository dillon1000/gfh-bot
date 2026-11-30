enum MarketCardView {
    static func render(_ market: Market, _ outcomes: [MarketOutcome]) -> UIMessage {
        var message = MarketView.render(market, outcomes)
        if let url = MarketListView.link(market) {
            message.append(UI.container([UI.row([UI.link("Open", url)])]))
        }
        return message
    }
}
