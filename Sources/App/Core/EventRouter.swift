import DiscordBM
import Vapor

struct EventRouter: Sendable {
    let bot: Bot

    func route(_ event: Gateway.Event) async {
        if case let .interactionCreate(interaction) = event.data {
            await handle(interaction)
        }
        for feature in bot.features {
            do {
                try await feature.event(event, bot)
            } catch {
                bot.logger.report(error: error)
            }
        }
    }

    private func handle(_ interaction: Interaction) async {
        let ctx = InteractionContext(bot: bot, interaction: interaction)
        do {
            switch interaction.data {
            case let .applicationCommand(data):
                guard let feature = bot.feature(forCommand: data.name) else { return }
                if interaction.type == .applicationCommandAutocomplete {
                    try await feature.autocomplete(ctx, data)
                } else {
                    try await feature.command(ctx, data)
                }
            case let .messageComponent(data):
                guard let id = CustomID(data.custom_id), let feature = bot.feature(forPrefix: id.prefix) else { return }
                try await feature.component(ctx, id, data)
            case let .modalSubmit(data):
                guard let id = CustomID(data.custom_id), let feature = bot.feature(forPrefix: id.prefix) else { return }
                try await feature.modal(ctx, id, data)
            default:
                return
            }
        } catch let error as UserError {
            try? await ctx.fail(error.message)
        } catch {
            bot.logger.report(error: error)
            try? await ctx.fail("Something went wrong.")
        }
    }
}
