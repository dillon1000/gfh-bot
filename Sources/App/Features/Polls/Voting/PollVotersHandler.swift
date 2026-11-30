enum PollVotersHandler {
    static func show(_ ctx: InteractionContext, _ id: CustomID) async throws {
        let service = PollService(bot: ctx.bot)
        let poll = try await service.find(id[0], guildId: ctx.guildId().rawValue)
        guard poll.canSeeResults(userId: ctx.userId.rawValue, manager: ctx.isManager) else { throw UserError("Hidden until close.") }
        let entries = try await service.votes(poll).map { PollVoterEntry(userId: $0.userId, choices: $0.choices, other: $0.other, text: $0.text) }
        let sections = PollVoterList.sections(choices: poll.choices, entries: entries, anonymous: poll.anonymous)
        try await ctx.reply(PollVotersView.message(poll, sections: sections, voters: entries.count))
    }
}
