import DiscordBM
import Fluent

struct MarketsFeature: Feature {
    let prefix = "market"

    var commands: [Payloads.ApplicationCommandCreate] { [MarketCommand.definition] }
    var migrations: [any Migration] { MarketMigrations.all }

    func command(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let path = data.path
        if MarketAccess.requiresManageServer(path) { try ctx.require(.manageGuild) }
        switch path {
        case ["config", "set"]: try await ConfigSetCommand.run(ctx, data)
        case ["config", "view"]: try await ConfigViewCommand.run(ctx, data)
        case ["config", "disable"]: try await ConfigDisableCommand.run(ctx, data)
        case ["create"]: try await CreateMarketCommand.run(ctx, data)
        case ["edit"]: try await EditMarketCommand.run(ctx, data)
        case ["add-outcomes"]: try await AddOutcomesCommand.run(ctx, data)
        case ["view"]: try await ViewMarketCommand.run(ctx, data)
        case ["list"]: try await ListMarketsCommand.run(ctx, data)
        case ["trade"]: try await TradeCommand.run(ctx, data)
        case ["pause-trading"]: try await PauseTradingCommand.run(ctx, data)
        case ["resolve"]: try await ResolveCommand.run(ctx, data)
        case ["resolve-outcome"]: try await ResolveOutcomeCommand.run(ctx, data)
        case ["cancel"]: try await CancelMarketCommand.run(ctx, data)
        case ["traders"]: try await TradersCommand.run(ctx, data)
        case ["portfolio"]: try await PortfolioCommand.run(ctx, data)
        case ["profile"]: try await ProfileCommand.run(ctx, data)
        case ["leaderboard"]: try await LeaderboardCommand.run(ctx, data)
        case ["grant"]: try await GrantCommand.run(ctx, data)
        default: break
        }
    }

    func autocomplete(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try await MarketAutocomplete.run(ctx, data)
    }

    func component(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.MessageComponent) async throws {
        switch id.action {
        case MarketView.tradeAction: try await TradeButtonHandler.run(ctx, id)
        case MarketListView.action: try await ListMarketsCommand.page(ctx, id)
        default: break
        }
    }

    func modal(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.ModalSubmit) async throws {
        guard id.action == TradeModalView.action else { return }
        try await TradeButtonHandler.submit(ctx, id, data)
    }

    func tick(_ bot: Bot) async throws {
        try await MarketTicker.run(bot)
    }
}
