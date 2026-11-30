import DiscordBM

enum MarketCommand {
    static let name = "market"

    static var definition: Payloads.ApplicationCommandCreate {
        typealias O = MarketOptions
        return Payloads.ApplicationCommandCreate(
            name: name,
            description: "Prediction markets",
            options: [
                O.group("config", "Settings", [
                    O.sub("set", "Configure markets", [
                        O.forum("forum", "Forum for market posts"),
                        O.number("starting-balance", "Starting balance", min: 0),
                        O.number("liquidity", "Default liquidity (b)"),
                    ]),
                    O.sub("view", "Show settings"),
                    O.sub("disable", "Turn markets off"),
                ]),
                O.sub("create", "Create a market", [
                    O.string("question", "Question", required: true, maxLength: 200),
                    O.string("outcomes", "Outcomes, comma separated", required: true),
                    O.string("closes", "Close time: 7d, 12h, 2026-12-31 18:00 (UTC)", required: true),
                    O.mode,
                    O.number("liquidity", "Liquidity (b)"),
                    O.tags,
                    O.style,
                    O.string("description", "Details", maxLength: 1000),
                ]),
                O.sub("edit", "Edit a market", [
                    O.market,
                    O.string("question", "Question", maxLength: 200),
                    O.string("description", "Details", maxLength: 1000),
                    O.closes,
                    O.tags,
                    O.style,
                ]),
                O.sub("add-outcomes", "Add outcomes", [O.market, O.string("outcomes", "Outcomes, comma separated", required: true)]),
                O.sub("view", "Show a market", [O.market]),
                O.sub("list", "Open markets"),
                O.sub("trade", "Buy or sell", [
                    O.market,
                    O.outcome,
                    O.string("action", "Buy or sell", required: true, choices: [TradeAction.buy.rawValue, TradeAction.sell.rawValue]),
                    O.number("amount", "Amount", required: true),
                    O.string("unit", "Coins or shares", choices: [TradeUnit.coins.rawValue, TradeUnit.shares.rawValue]),
                    O.string("side", "Yes or no (independent)", choices: ShareSide.allCases.map(\.rawValue)),
                ]),
                O.sub("pause-trading", "Pause or resume trading", [O.market]),
                O.sub("resolve", "Resolve and pay out", [
                    O.market,
                    O.string("winners", "Winning outcomes, comma separated (or none)", required: true, autocomplete: true),
                ]),
                O.sub("resolve-outcome", "Resolve one outcome", [
                    O.market,
                    O.outcome,
                    O.string("result", "Result", required: true, choices: [OutcomeResult.yes.rawValue, OutcomeResult.no.rawValue]),
                ]),
                O.sub("cancel", "Cancel and refund", [O.market]),
                O.sub("traders", "Top holders", [O.market]),
                O.sub("portfolio", "Positions and balance", [O.user("user", "User")]),
                O.sub("profile", "Forecasting record", [O.user("user", "User")]),
                O.sub("leaderboard", "Top traders", [O.string("by", "Ranking", choices: LeaderboardMetric.allCases.map(\.rawValue))]),
                O.sub("grant", "Give currency", [
                    O.user("user", "User", required: true),
                    O.number("amount", "Amount", required: true),
                    O.string("note", "Note", maxLength: 200),
                ]),
            ],
            contexts: [.guild]
        )
    }
}
