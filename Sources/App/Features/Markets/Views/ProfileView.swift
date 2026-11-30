enum ProfileView {
    static func render(user: String, record: ForecastRecord) -> UIMessage {
        let accuracy = record.accuracy.map(MarketFormat.percent) ?? "-"
        let brier = record.brier.map { String(format: "%.3f", $0) } ?? "-"
        let text = """
        ## Record
        <@\(user)>
        Markets **\(record.markets)** · Forecasts **\(record.forecasts)**
        P&L **\(MarketFormat.signed(record.pnl))**
        Accuracy **\(accuracy)** · Brier **\(brier)**
        """
        return [UI.container([UI.text(text)])]
    }
}
