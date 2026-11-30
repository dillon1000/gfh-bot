import DiscordBM
import Foundation

enum WizardActions {
    static func open(_ ctx: InteractionContext, draft: PollDraft) async throws {
        try await ctx.savePollDraft(draft)
        try await ctx.reply(WizardView.message(draft))
    }

    static func handle(_ ctx: InteractionContext, _ action: String, _ data: Interaction.MessageComponent) async throws {
        var draft = try await ctx.loadPollDraft()
        let values = data.values ?? []
        switch action {
        case "page": draft.page = values.first.flatMap(WizardPage.init) ?? draft.page
        case "mode":
            draft.config.mode = values.first.flatMap(PollMode.init) ?? draft.config.mode
            if draft.config.mode == .freeform {
                draft.config.threshold = nil
                draft.config.thresholdChoice = nil
            }
        case "anon": draft.config.anonymous.toggle()
        case "hide": draft.config.hideResults.toggle()
        case "thread": draft.config.thread.toggle()
        case "other": draft.config.allowOther.toggle()
        case "allow": draft.config.allowedRoles = values
        case "block": draft.config.blockedRoles = values
        case "rrole": draft.config.reminderRole = values.first
        case "chan": draft.config.channel = values.first
        case "tchoice": draft.config.thresholdChoice = values.first.flatMap { Int($0) }
        case "text", "choices", "rules", "timing": return try await WizardModals.open(ctx, action, draft.config)
        case "discard":
            try await ctx.bot.drafts.delete(ctx.pollDraftKey)
            return try await ctx.update([UI.container([UI.text("Discarded.")])])
        case "post": return try await post(ctx, draft)
        default: return
        }
        try await ctx.savePollDraft(draft)
        try await ctx.update(WizardView.message(draft))
    }

    static func post(_ ctx: InteractionContext, _ draft: PollDraft) async throws {
        try draft.config.validate()
        _ = try PollService.closeDate(draft.config.close, now: Date())
        try await ctx.deferUpdate()
        let poll = try await PollService(bot: ctx.bot).publish(draft.config, guildId: ctx.guildId().rawValue, creatorId: ctx.userId.rawValue)
        try await ctx.bot.drafts.delete(ctx.pollDraftKey)
        var children: [UIComponent] = [UI.text("Posted.")]
        if let url = PollService(bot: ctx.bot).url(poll) { children.append(UI.row([UI.link("View", url)])) }
        try await ctx.update([UI.container(children, accent: UI.success)])
    }
}
