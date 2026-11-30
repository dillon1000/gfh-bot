import DiscordBM
import Fluent
import Foundation

enum ProfileCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        let user = data.string("user") ?? ctx.userId.rawValue
        try await ctx.reply(ProfileView.render(user: user, record: record(guild: guild, user: user, on: ctx.db)))
    }

    static func record(guild: String, user: String, on db: any Database) async throws -> ForecastRecord {
        let kinds: [LedgerKind] = [.buy, .sell, .payout]
        let entries = try await MarketLedgerEntry.query(on: db)
            .filter(\.$guildID == guild)
            .filter(\.$userID == user)
            .filter(\.$kind ~~ kinds)
            .sort(\.$createdAt)
            .all()
        let outcomeIDs = Array(Set(entries.compactMap(\.outcomeID)))
        guard !outcomeIDs.isEmpty else { return ForecastRecord(samples: []) }
        let outcomes = try await MarketOutcome.query(on: db).filter(\.$id ~~ outcomeIDs).all()
        let marketIDs = Array(Set(outcomes.map(\.marketID)))
        let cancelled = try await Set(Market.query(on: db).filter(\.$id ~~ marketIDs).filter(\.$status == .cancelled).all().compactMap(\.id))
        var resolved: [UUID: (market: UUID, yes: Bool)] = [:]
        for outcome in outcomes {
            guard let id = outcome.id, let result = outcome.result, !cancelled.contains(outcome.marketID) else { continue }
            resolved[id] = (outcome.marketID, result == .yes)
        }
        let samples = entries.compactMap { entry -> ForecastSample? in
            guard let outcomeID = entry.outcomeID, let info = resolved[outcomeID] else { return nil }
            return ForecastSample(
                market: info.market.uuidString,
                outcome: outcomeID.uuidString,
                probability: entry.kind == .payout ? nil : entry.probability,
                cash: entry.amount,
                resolvedYes: info.yes
            )
        }
        return ForecastRecord(samples: samples)
    }
}
