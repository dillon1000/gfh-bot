import Fluent

struct AddStarPostPreview: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(StarPost.schema)
            .field("preview_link", .string)
            .field("preview", .json)
            .field("preview_png", .data)
            .field("embed_preview", .json)
            .update()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(StarPost.schema)
            .deleteField("preview_link")
            .deleteField("preview")
            .deleteField("preview_png")
            .deleteField("embed_preview")
            .update()
    }
}
