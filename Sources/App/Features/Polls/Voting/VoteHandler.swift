import DiscordBM
import Foundation

enum VoteHandler {
    static func component(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.MessageComponent) async throws {
        let service = PollService(bot: ctx.bot)
        let poll = try await service.find(id[0], guildId: ctx.guildId().rawValue)
        try service.ensureCanVote(poll, roles: ctx.roles.map(\.rawValue))
        switch id.action {
        case "b":
            guard let index = id[1].flatMap({ Int($0) }) else { return }
            try await cast(ctx, service, poll, Ballot(choices: [index]))
        case "o":
            try await openOther(ctx, poll, selected: [])
        case "s":
            let values = data.values ?? []
            let selected = values.compactMap { Int($0) }
            if values.contains(PollVoteControls.other) {
                try await openOther(ctx, poll, selected: selected)
            } else {
                try await cast(ctx, service, poll, Ballot(choices: selected))
            }
        case "f":
            try await ctx.modal(CustomID("poll", "fm", [id[0] ?? ""]), title: "Answer", [
                UI.input("Answer", "a", long: true, maxLength: 1000),
            ])
        default:
            return
        }
    }

    static func submit(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.ModalSubmit) async throws {
        let service = PollService(bot: ctx.bot)
        let poll = try await service.find(id[0], guildId: ctx.guildId().rawValue)
        switch id.action {
        case "om":
            let selected = (id[1] ?? "").split(separator: ",").compactMap { Int($0) }
            try await cast(ctx, service, poll, Ballot(choices: selected, other: data.value("o")))
        default:
            try await cast(ctx, service, poll, Ballot(choices: [], text: data.value("a")))
        }
    }

    private static func openOther(_ ctx: InteractionContext, _ poll: Poll, selected: [Int]) async throws {
        let id = CustomID("poll", "om", [poll.id?.uuidString ?? "", selected.map(String.init).joined(separator: ",")])
        try await ctx.modal(id, title: "Other", [UI.input("Other", "o", maxLength: 200)])
    }

    private static func cast(_ ctx: InteractionContext, _ service: PollService, _ poll: Poll, _ ballot: Ballot) async throws {
        try await service.vote(poll, userId: ctx.userId.rawValue, roles: ctx.roles.map(\.rawValue), ballot: ballot)
        try await ctx.reply("Voted.")
        do {
            try await service.refresh(poll)
        } catch {
            ctx.bot.logger.report(error: error)
        }
    }
}
