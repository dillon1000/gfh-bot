enum ConfigView {
    static func render(_ config: MarketConfig?) -> UIMessage {
        let forum = config?.forumChannelID.map { "<#\($0)>" } ?? "-"
        let text = """
        ## Markets
        Status **\(config?.enabled == true ? "On" : "Off")**
        Forum \(forum)
        Start **\(MarketFormat.coins(config?.startingBalance ?? MarketConfig.defaultStartingBalance))**
        Liquidity **\(MarketFormat.number(config?.defaultLiquidity ?? MarketConfig.defaultLiquidity))**
        """
        return [UI.container([UI.text(text)])]
    }
}
