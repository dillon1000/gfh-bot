import Fluent
import Foundation

final class MarketOutcome: Model, @unchecked Sendable {
    static let schema = "market_outcomes"

    @ID(key: .id) var id: UUID?
    @Field(key: "market_id") var marketID: UUID
    @Field(key: "sort_index") var index: Int
    @Field(key: "label") var label: String
    @Field(key: "q_yes") var qYes: Double
    @Field(key: "q_no") var qNo: Double
    @OptionalField(key: "result") var result: OutcomeResult?

    init() {}

    init(marketID: UUID, index: Int, state: OutcomeState) {
        self.marketID = marketID
        self.index = index
        label = state.label
        qYes = state.qYes
        qNo = state.qNo
        result = state.result
    }

    var state: OutcomeState { OutcomeState(label: label, qYes: qYes, qNo: qNo, result: result) }

    static func forMarket(_ marketID: UUID, on db: any Database) async throws -> [MarketOutcome] {
        try await query(on: db).filter(\.$marketID == marketID).sort(\.$index).all()
    }
}
