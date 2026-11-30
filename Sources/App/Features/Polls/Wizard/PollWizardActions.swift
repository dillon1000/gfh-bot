import DiscordBM
import Foundation

enum PollWizardActions {
    static func open(_ ctx: InteractionContext, draft: PollDraft) async throws {
        var draft = draft
        draft.config.channel = try ctx.channelId().rawValue
        try await ctx.savePollDraft(draft)
        try await ctx.reply(PollWizardView.message(draft))
    }

    static func handle(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.MessageComponent) async throws {
        var draft = try await ctx.loadPollDraft()
        let values = data.values ?? []
        let mode = draft.config.mode
        var error: String?
        do {
            switch id[0] {
            case "type":
                guard let picked = id[1].flatMap(PollMode.init) else { return }
                PollWizardFlow.apply(picked, to: &draft.config)
                draft.typed = true
                draft.step = PollWizardFlow.next(.type, picked) ?? .question
            case "next":
                try PollWizardFlow.check(draft.step, draft.config, now: Date())
                draft.step = PollWizardFlow.next(draft.step, mode) ?? draft.step
            case "back": draft.step = PollWizardFlow.previous(draft.step, mode) ?? draft.step
            case "other": draft.config.allowOther.toggle()
            case "anon": draft.config.anonymous.toggle()
            case "hide": draft.config.hideResults.toggle()
            case "thread": draft.config.thread.toggle()
            case "allow": draft.config.allowedRoles = values
            case "block": draft.config.blockedRoles = values
            case "tchoice": draft.config.thresholdChoice = values.first.flatMap { Int($0) }
            case "rrole": draft.config.reminderRole = values.first
            case "chan": draft.config.channel = values.first ?? draft.config.channel
            case "text", "choices", "rules", "timing": return try await PollWizardModals.open(ctx, id[0] ?? "", draft)
            case "cancel":
                try await ctx.bot.drafts.delete(ctx.pollDraftKey)
                return try await ctx.update([UI.container([UI.text("Cancelled.")])])
            case "post": return try await post(ctx, draft)
            default: return
            }
        } catch let failure as UserError {
            error = failure.message
        }
        try await ctx.savePollDraft(draft)
        try await ctx.update(PollWizardView.message(draft, error: error))
    }

    private static func post(_ ctx: InteractionContext, _ draft: PollDraft) async throws {
        try PollWizardFlow.check(.post, draft.config, now: Date())
        try await ctx.deferUpdate()
        let service = PollService(bot: ctx.bot)
        let poll = try await service.publish(PollWizardFlow.postable(draft.config), guildId: ctx.guildId().rawValue, creatorId: ctx.userId.rawValue)
        try await ctx.bot.drafts.delete(ctx.pollDraftKey)
        var children: [UIComponent] = [UI.text("Posted.")]
        if let url = service.url(poll) { children.append(UI.row([UI.link("View", url)])) }
        try await ctx.update([UI.container(children, accent: UI.success)])
    }
}
