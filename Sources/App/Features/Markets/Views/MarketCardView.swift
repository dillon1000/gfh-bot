enum MarketCardView {
    static func render(_ market: Market, _ outcomes: [MarketOutcome], chart: ChartImage? = nil) -> UIMessage {
        var message = MarketView.render(market, outcomes, chart: chart)
        if let url = MarketListView.link(market) {
            message.append(UI.container([UI.row([UI.link("Open", url)])]))
        }
        return message
    }
}
