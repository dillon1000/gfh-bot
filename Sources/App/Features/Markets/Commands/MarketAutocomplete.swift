import DiscordBM
import Fluent

enum MarketAutocomplete {
    typealias Choice = ApplicationCommand.Option.Choice

    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        guard let focused = data.focused, let guild = ctx.interaction.guild_id?.rawValue else { return try await ctx.autocomplete([]) }
        let input = data.string(focused.name) ?? ""
        let choices: [Choice]
        switch focused.name {
        case "market":
            choices = try await markets(guild: guild, input: input, statuses: MarketAccess.autocompleteStatuses(data.path.first), on: ctx.db)
        case "outcome":
            choices = try await outcomes(guild: guild, data: data, input: input, on: ctx.db)
        case "winners":
            choices = try await winners(guild: guild, data: data, input: input, on: ctx.db)
        default:
            choices = []
        }
        try await ctx.autocomplete(choices)
    }

    static func markets(guild: String, input: String, statuses: Set<MarketStatus>, on db: any Database) async throws -> [Choice] {
        let needle = input.lowercased().trimmingCharacters(in: .whitespaces)
        return try await Market.query(on: db)
            .filter(\.$guildID == guild)
            .filter(\.$status ~~ Array(statuses))
            .sort(\.$number, .descending)
            .limit(200)
            .all()
            .filter { needle.isEmpty || $0.title.lowercased().contains(needle) }
            .prefix(25)
            .map { Choice(name: String($0.title.prefix(100)), value: .string(String($0.number))) }
    }

    static func outcomes(guild: String, data: Interaction.ApplicationCommand, input: String, on db: any Database) async throws -> [Choice] {
        guard let raw = data.string("market"), let market = try? await MarketLookup.find(raw, guild: guild, on: db) else { return [] }
        let list = try await MarketOutcome.forMarket(market.requireID(), on: db)
        let book = MarketBook(market: market, outcomes: list)
        let needle = input.lowercased()
        return list.indices
            .filter { list[$0].result == nil && (needle.isEmpty || list[$0].label.lowercased().contains(needle)) }
            .prefix(25)
            .map { Choice(name: String("\(list[$0].label) · \(MarketFormat.percent(book.probability($0)))".prefix(100)), value: .string(String($0))) }
    }

    static func winners(guild: String, data: Interaction.ApplicationCommand, input: String, on db: any Database) async throws -> [Choice] {
        guard let raw = data.string("market"), let market = try? await MarketLookup.find(raw, guild: guild, on: db) else { return [] }
        let labels = try await MarketOutcome.forMarket(market.requireID(), on: db).map(\.label)
        var values = WinnerParser.suggestions(input, labels: labels)
        if market.mode.winnerRule == .eachOutcome, input.trimmingCharacters(in: .whitespaces).isEmpty { values.insert(WinnerParser.noneToken, at: 0) }
        return values.prefix(25).map { Choice(name: $0, value: .string($0)) }
    }
}
