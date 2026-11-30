import Fluent
import Foundation

final class MarketPriceSnapshot: Model, @unchecked Sendable {
    static let schema = "market_price_snapshots"
    static let historyLimit = 5000

    @ID(key: .id) var id: UUID?
    @Field(key: "market_id") var marketID: UUID
    @Field(key: "probabilities") var probabilities: [Double]
    @Field(key: "volume") var volume: Double
    @Field(key: "recorded_at") var recordedAt: Date

    init() {}

    init(marketID: UUID, probabilities: [Double], volume: Double, recordedAt: Date = Date()) {
        self.marketID = marketID
        self.probabilities = probabilities
        self.volume = volume
        self.recordedAt = recordedAt
    }

    var point: MarketPricePoint { MarketPricePoint(at: recordedAt, probabilities: probabilities, volume: volume) }

    static func record(_ marketID: UUID, _ book: MarketBook, volume: Double = 0, on db: any Database) async throws {
        try await MarketPriceSnapshot(marketID: marketID, probabilities: book.probabilities, volume: volume).create(on: db)
    }

    static func history(_ marketID: UUID, on db: any Database) async throws -> [MarketPricePoint] {
        try await query(on: db)
            .filter(\.$marketID == marketID)
            .sort(\.$recordedAt, .descending)
            .limit(historyLimit)
            .all()
            .reversed()
            .map(\.point)
    }
}
