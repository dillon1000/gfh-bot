import DiscordBM
import Fluent

struct RemovalsFeature: Feature {
    let prefix = "remove"

    var commands: [Payloads.ApplicationCommandCreate] { [RemoveCommand.definition] }

    var migrations: [any Migration] {
        [CreateRemovalSettings(), CreateRemovalRequests(), CreateRemovalSupports()]
    }

    func command(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try await RemoveCommand.handle(ctx, data)
    }

    func component(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.MessageComponent) async throws {
        guard id.action == "second" else { return }
        try await RemoveCommand.second(ctx, id)
    }

    func tick(_ bot: Bot) async throws {
        try await RemovalService(bot: bot).tick()
    }
}
