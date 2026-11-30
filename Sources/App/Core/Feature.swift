import DiscordBM
import Fluent

protocol Feature: Sendable {
    var prefix: String { get }
    var commands: [Payloads.ApplicationCommandCreate] { get }
    var migrations: [any Migration] { get }
    func command(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws
    func autocomplete(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws
    func component(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.MessageComponent) async throws
    func modal(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.ModalSubmit) async throws
    func event(_ event: Gateway.Event, _ bot: Bot) async throws
    func observe(_ event: Gateway.Event, _ bot: Bot)
    func tick(_ bot: Bot) async throws
}

extension Feature {
    var commands: [Payloads.ApplicationCommandCreate] { [] }
    var migrations: [any Migration] { [] }
    func command(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {}
    func autocomplete(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {}
    func component(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.MessageComponent) async throws {}
    func modal(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.ModalSubmit) async throws {}
    func event(_ event: Gateway.Event, _ bot: Bot) async throws {}
    func observe(_ event: Gateway.Event, _ bot: Bot) {}
    func tick(_ bot: Bot) async throws {}
}
