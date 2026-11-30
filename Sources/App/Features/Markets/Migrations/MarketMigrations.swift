import Fluent

enum MarketMigrations {
    static var all: [any Migration] {
        [
            CreateMarketConfigs(),
            CreateMarketWallets(),
            CreateMarkets(),
            CreateMarketOutcomes(),
            CreateMarketPositions(),
            CreateMarketLedger(),
            CreateMarketPriceSnapshots(),
        ]
    }
}
