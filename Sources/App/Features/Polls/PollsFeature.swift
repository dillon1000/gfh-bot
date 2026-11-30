import DiscordBM
import Fluent

struct PollsFeature: Feature {
    let prefix = "poll"

    var commands: [Payloads.ApplicationCommandCreate] { PollCommands.all }

    var migrations: [any Migration] {
        [CreatePolls(), CreatePollVotes(), CreatePollVoteEvents(), CreatePollReminders(), AddPollChartState()]
    }

    func command(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        switch data.name {
        case "poll-builder":
            let draft = (try? await ctx.bot.drafts.get(ctx.pollDraftKey, as: PollDraft.self)) ?? PollDraft()
            try await PollWizardActions.open(ctx, draft: draft)
        case "poll-results": try await ViewCommands.results(ctx, data)
        case "poll-export": try await ViewCommands.export(ctx, data)
        case "poll-audit": try await ViewCommands.audit(ctx, data)
        case "poll-manage": try await ManageCommand.handle(ctx, data)
        default: return
        }
    }

    func autocomplete(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try await ViewCommands.autocomplete(ctx, data)
    }

    func component(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.MessageComponent) async throws {
        switch id.action {
        case "w": try await PollWizardActions.handle(ctx, id, data)
        case "r": try await PollVotersHandler.show(ctx, id)
        default: try await VoteHandler.component(ctx, id, data)
        }
    }

    func modal(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.ModalSubmit) async throws {
        switch id.action {
        case "wm": try await PollWizardModals.submit(ctx, id[0] ?? "", data)
        case "em": try await ManageCommand.submitEdit(ctx, id, data)
        default: try await VoteHandler.submit(ctx, id, data)
        }
    }

    func tick(_ bot: Bot) async throws {
        try await PollService(bot: bot).tick()
    }
}
