import DiscordBM
import Foundation

enum ManageCommand {
    static func handle(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let service = PollService(bot: ctx.bot)
        let poll = try await service.find(data.string("poll"), guildId: ctx.guildId().rawValue)
        guard poll.canManage(userId: ctx.userId.rawValue, manager: ctx.isManager) else { throw UserError("Creator or managers only.") }
        switch data.path.first {
        case "edit":
            try await ctx.modal(CustomID("poll", "em", [poll.id?.uuidString ?? ""]), title: "Edit", [
                UI.input("Question", "q", value: poll.question, maxLength: 300),
                UI.input("Details", "d", long: true, value: poll.details, required: false, maxLength: 2000),
                UI.input("Close (UTC)", "close", value: TimeParser.stamp(poll.closesAt), required: false, maxLength: 60),
            ])
        case "cancel":
            try await service.cancel(poll)
            try await ctx.reply("Cancelled.")
        case "reopen":
            try await service.reopen(poll, until: PollService.closeDate(data.requireString("close"), now: Date()))
            try await ctx.reply("Reopened.")
        case "extend":
            let raw = try data.requireString("by")
            let target = try TimeParser.duration(raw).map { poll.closesAt.addingTimeInterval($0) } ?? PollService.closeDate(raw, now: Date())
            try await service.extend(poll, to: target)
            try await ctx.reply("Extended to \(PollFormat.time(target, "f")).")
        case "duplicate":
            var config = poll.config
            PollWizardFlow.apply(config.mode, to: &config)
            try await PollWizardActions.open(ctx, draft: PollDraft(config: config, step: .question, typed: true))
        default:
            return
        }
    }

    static func submitEdit(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.ModalSubmit) async throws {
        let service = PollService(bot: ctx.bot)
        let poll = try await service.find(id[0], guildId: ctx.guildId().rawValue)
        guard poll.canManage(userId: ctx.userId.rawValue, manager: ctx.isManager) else { throw UserError("Creator or managers only.") }
        guard let question = data.value("q") else { throw UserError("Question required.") }
        let close = try data.value("close").map { raw in
            raw == TimeParser.stamp(poll.closesAt) ? poll.closesAt : try PollService.closeDate(raw, now: Date())
        }
        try await service.edit(poll, question: question, details: data.value("d"), closesAt: close)
        try await ctx.reply("Saved.")
    }
}
