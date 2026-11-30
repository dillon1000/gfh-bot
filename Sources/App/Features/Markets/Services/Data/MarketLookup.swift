import Fluent
import Foundation

extension MarketBook {
    init(market: Market, outcomes: [MarketOutcome]) {
        self.init(mode: market.mode, liquidity: market.liquidity, outcomes: outcomes.map(\.state))
    }
}

enum MarketLookup {
    static func find(_ raw: String, guild: String, on db: any Database) async throws -> Market {
        let text = raw.trimmingCharacters(in: .whitespaces)
        if let number = Int(String(text.drop { $0 == "#" })),
           let market = try await Market.query(on: db).filter(\.$guildID == guild).filter(\.$number == number).first() {
            return market
        }
        let recent = try await Market.query(on: db).filter(\.$guildID == guild).sort(\.$number, .descending).limit(200).all()
        let needle = text.lowercased()
        guard !needle.isEmpty, let market = recent.first(where: { $0.question.lowercased() == needle })
            ?? recent.first(where: { $0.question.lowercased().contains(needle) }) else {
            throw UserError("Market not found.")
        }
        return market
    }

    static func outcomeIndex(_ raw: String, in outcomes: [MarketOutcome]) throws -> Int {
        let text = raw.trimmingCharacters(in: .whitespaces)
        if let index = Int(text), outcomes.indices.contains(index) { return index }
        if let index = outcomes.firstIndex(where: { $0.label.lowercased() == text.lowercased() }) { return index }
        throw UserError("Unknown outcome.")
    }
}
