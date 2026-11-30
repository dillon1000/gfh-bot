import DiscordBM
import Fluent

struct ReactionRoles: Feature {
    let prefix = "rr"

    var commands: [Payloads.ApplicationCommandCreate] { [ReactionRoleCommands.panels, ReactionRoleCommands.builder] }

    var migrations: [any Migration] { [CreateRolePanel(), CreateRolePanelOption()] }

    func command(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        if data.name == ReactionRoleCommands.builder.name { return try await BuilderCommand.run(ctx, data) }
        switch data.path.first {
        case "create": try await CreatePanelCommand.run(ctx, data)
        case "list": try await ListPanelsCommand.run(ctx)
        case "delete": try await DeletePanelCommand.run(ctx, data)
        default: return
        }
    }

    func autocomplete(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try await PanelAutocomplete.run(ctx, data)
    }

    func component(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.MessageComponent) async throws {
        switch id.action {
        case "set": try await SelectionHandler.set(ctx, id, data.values ?? [])
        case "clear": try await SelectionHandler.set(ctx, id, [])
        case "pick": try await SelectionHandler.pick(ctx, id)
        case "cr": try await CreatePanelCommand.rolesPicked(ctx, data)
        case "b": try await BuilderActions.handle(ctx, id, data)
        default: return
        }
    }

    func modal(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.ModalSubmit) async throws {
        guard id.action == "b" else { return }
        try await BuilderModals.handle(ctx, id, data)
    }

    func event(_ event: Gateway.Event, _ bot: Bot) async throws {
        switch event.data {
        case let .messageDelete(message):
            try await PanelStore.deleteByMessages([message.id.rawValue], on: bot.db)
        case let .messageDeleteBulk(messages):
            try await PanelStore.deleteByMessages(messages.ids.map(\.rawValue), on: bot.db)
        default:
            return
        }
    }
}
