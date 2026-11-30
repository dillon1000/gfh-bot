import Fluent
import Foundation

struct MarketHolding: Sendable {
    let market: Market
    let outcome: MarketOutcome
    let position: MarketPosition
    let price: Double

    var value: Double { position.shares * price }
}

enum MarketHoldings {
    static func open(guild: String, user: String? = nil, market: UUID? = nil, on db: any Database) async throws -> [MarketHolding] {
        let query = MarketPosition.query(on: db)
            .filter(\.$guildID == guild)
            .filter(\.$settled == false)
            .filter(\.$shares > TradeEngine.epsilon)
        if let user { query.filter(\.$userID == user) }
        if let market { query.filter(\.$marketID == market) }
        let positions = try await query.all()
        let marketIDs = Array(Set(positions.map(\.marketID)))
        guard !marketIDs.isEmpty else { return [] }
        let markets = try await Market.query(on: db).filter(\.$id ~~ marketIDs).all()
        let outcomes = try await MarketOutcome.query(on: db).filter(\.$marketID ~~ marketIDs).sort(\.$index).all()
        let outcomesByMarket = Dictionary(grouping: outcomes, by: \.marketID)
        var books: [UUID: (Market, [MarketOutcome], MarketBook)] = [:]
        for market in markets {
            guard let id = market.id else { continue }
            let list = outcomesByMarket[id] ?? []
            books[id] = (market, list, MarketBook(market: market, outcomes: list))
        }
        return positions.compactMap { position in
            guard let (market, list, book) = books[position.marketID],
                  let index = list.firstIndex(where: { $0.id == position.outcomeID }) else { return nil }
            return MarketHolding(market: market, outcome: list[index], position: position, price: book.price(index, position.side))
        }
    }

    static func valueByUser(guild: String, on db: any Database) async throws -> [String: Double] {
        try await open(guild: guild, on: db).reduce(into: [:]) { $0[$1.position.userID, default: 0] += $1.value }
    }
}
