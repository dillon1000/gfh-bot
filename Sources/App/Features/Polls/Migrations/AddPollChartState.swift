import Fluent

struct AddPollChartState: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Poll.schema)
            .field("chart_dirty", .bool)
            .field("charted_at", .datetime)
            .update()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Poll.schema)
            .deleteField("chart_dirty")
            .deleteField("charted_at")
            .update()
    }
}
