import DiscordBM
import Fluent
import Foundation
import NIOCore

enum ViewCommands {
    static func load(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws -> (PollService, Poll) {
        let service = PollService(bot: ctx.bot)
        let poll = try await service.find(data.string("poll"), guildId: ctx.guildId().rawValue)
        guard poll.canSeeResults(userId: ctx.userId.rawValue, manager: ctx.isManager) else { throw UserError("Hidden until close.") }
        return (service, poll)
    }

    static func results(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let (service, poll) = try await load(ctx, data)
        let votes = try await service.votes(poll)
        let tally = Tally(choiceCount: poll.choices.count, ballots: votes.map(\.ballot))
        try await ctx.deferReply()
        let image = await service.chart(poll, tally, hidden: false)
        try await ctx.reply(ResultsView.message(poll, tally, votes: votes, url: service.url(poll), chart: image), files: image.map { [$0.file] } ?? [])
    }

    static func export(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let (service, poll) = try await load(ctx, data)
        let rows = try await service.votes(poll).map {
            ExportRow(userId: $0.userId, choices: $0.choices, other: $0.other, text: $0.text, updatedAt: $0.updatedAt ?? $0.createdAt ?? Date())
        }
        let csv = PollCSV.export(choices: poll.choices, anonymous: poll.anonymous, rows: rows)
        let name = "poll-\(poll.id?.uuidString.prefix(8) ?? "export").csv"
        let message = [UI.container([UI.text("\(rows.count) votes."), .file(.init(file: .init(url: .attachment(name: name))))])]
        try await ctx.replyFile(message, file: RawFile(data: ByteBuffer(string: csv), filename: name))
    }

    static func audit(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let (service, poll) = try await load(ctx, data)
        let events = try await PollVoteEvent.query(on: service.db).filter(\.$poll.$id == poll.requireID()).sort(\.$createdAt).all()
        let lines = PollAuditLog.lines(events.map(\.entry), choices: poll.choices, anonymous: poll.anonymous)
        try await ctx.reply(AuditView.message(poll, lines: lines))
    }

    static func autocomplete(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let query = data.focused.flatMap { option -> String? in
            if case let .string(value) = option.value { return value }
            return nil
        } ?? ""
        let polls = try await PollService(bot: ctx.bot).recent(guildId: ctx.guildId().rawValue)
        let choices = polls
            .filter { query.isEmpty || $0.question.localizedCaseInsensitiveContains(query) }
            .prefix(25)
            .compactMap { poll -> ApplicationCommand.Option.Choice? in
                guard let id = poll.id?.uuidString else { return nil }
                let mark = poll.isOpen ? "" : "[\(poll.status.rawValue)] "
                return .init(name: PollFormat.truncate(mark + poll.question, 100), value: .string(id))
            }
        try await ctx.autocomplete(Array(choices))
    }
}
