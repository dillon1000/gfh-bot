import DiscordBM
import Fluent

struct StarboardFeature: Feature {
    let prefix = "star"

    var commands: [Payloads.ApplicationCommandCreate] { [StarboardCommand.payload] }

    var migrations: [any Migration] { [CreateStarConfig(), CreateStarReaction(), CreateStarPost(), AddStarPostPreview()] }

    func command(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        switch data.path.first {
        case "setup": try await StarSetupCommand.run(ctx, data)
        case "status": try await StatusCommand.run(ctx)
        case "disable": try await StarDisableCommand.run(ctx)
        case "leaderboard": try await StarLeaderboardCommand.run(ctx, data)
        default: return
        }
    }

    func component(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.MessageComponent) async throws {
        guard id.action == "ignore" else { return }
        try await IgnoreComponent.run(ctx, data)
    }

    func event(_ event: Gateway.Event, _ bot: Bot) async throws {
        try await ReactionListener(bot: bot).handle(event)
        try await MessageListener(bot: bot).handle(event)
    }

    func tick(_ bot: Bot) async throws {
        try await StarPublisher(bot: bot).retry()
    }
}
