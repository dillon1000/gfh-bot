@testable import App
import DiscordBM
import Fluent
import FluentPostgresDriver
import Foundation
import Logging
import Testing
import Vapor

@Suite(.enabled(if: ProcessInfo.processInfo.environment["TEST_DATABASE_URL"] != nil), .serialized)
struct AuditStorageTests {
    static let frames = [
        #"{"op":0,"s":1,"t":"MESSAGE_REACTION_ADD","d":\#(AuditSample.reaction)}"#,
        #"{"op":0,"s":2,"t":"MESSAGE_CREATE","d":{"id":"1576756328062255300","channel_id":"1220111111601524746","guild_id":"1195421459502334032","author":{"id":"1216788577363558481","username":"jacksotheracct","discriminator":"0","global_name":"Jack","avatar":null},"member":{"roles":[],"joined_at":"2024-07-19T17:26:29.643000+00:00","deaf":false,"mute":false,"flags":0},"content":"hello","timestamp":"2026-11-30T17:00:00.000000+00:00","edited_timestamp":null,"tts":false,"mention_everyone":false,"mentions":[],"mention_roles":[],"attachments":[],"embeds":[],"pinned":false,"type":0,"flags":0,"nonce":"123"}}"#,
        #"{"op":0,"s":3,"t":"PRESENCE_UPDATE","d":{"user":{"id":"1216788577363558481"},"guild_id":"1195421459502334032","status":"idle","activities":[{"name":"Custom Status","type":4,"state":"busy","created_at":1764522000000}],"client_status":{"desktop":"idle"}}}"#,
    ]

    @Test func dynamicColumnsRoundTrip() async throws {
        let app = try await Application.make(.testing)
        do {
            try await run(app)
        } catch {
            try await app.asyncShutdown()
            throw error
        }
        try await app.asyncShutdown()
    }

    private func run(_ app: Application) async throws {
        var postgres = try SQLPostgresConfiguration(url: ProcessInfo.processInfo.environment["TEST_DATABASE_URL"] ?? "")
        postgres.coreConfiguration.tls = .disable
        app.databases.use(.postgres(configuration: postgres), as: .psql)
        app.migrations.add(AuditLog().migrations)
        try await app.autoRevert()
        try await app.autoMigrate()
        let db = app.db
        let logger = Logger(label: "audit-test")
        let rows = try Self.frames.map(row)

        await AuditRowWriter.write(rows, on: db, logger: logger, columns: AuditColumns())
        let paths = Set(rows.flatMap { AuditFlattener.fields($0.payload).map(\.key) })
        #expect(try await AuditColumn.query(on: db).count() == paths.count)
        #expect(try await AuditEvent.query(on: db).count() == 3)
        #expect(try await count(db, "f_emoji__name", "❤️") == 1)
        #expect(try await count(db, "f_member__user__id", "1216788577363558481") == 1)
        #expect(try await count(db, "f_author__username", "jacksotheracct") == 1)
        #expect(try await count(db, "f_status", "idle") == 1)

        let reloaded = AuditColumns()
        let fields = rows.flatMap { AuditFlattener.fields($0.payload) }
        let mapping = await reloaded.columns(for: fields, on: db, logger: logger)
        #expect(mapping["emoji.name"] == "f_emoji__name")
        #expect(try await AuditColumn.query(on: db).count() == paths.count)

        try await AuditColumn.query(on: db).filter(\.$path == "emoji.name").delete()
        let racing = AuditColumns()
        let recovered = await racing.columns(for: fields, on: db, logger: logger)
        #expect(recovered["emoji.name"] == "f_emoji__name")
        #expect(try await AuditColumn.query(on: db).count() == paths.count)

        await AuditRowWriter.write(try Self.frames.map(row), on: db, logger: logger, columns: racing)
        #expect(try await AuditEvent.query(on: db).count() == 6)
        #expect(try await count(db, "f_emoji__name", "❤️") == 2)
    }

    private func row(_ frame: String) throws -> AuditRow {
        let event = try JSONDecoder().decode(Gateway.Event.self, from: Data(frame.utf8))
        let payload = AuditPayload.clean(event.auditPayload.map(JSONValue.object(encoding:)) ?? [:])
        return AuditRow(name: event.auditName, meta: EventMeta(name: event.auditName, payload: payload), payload: payload, receivedAt: Date())
    }

    private func count(_ db: any Database, _ column: String, _ value: String) async throws -> Int {
        try await AuditEvent.query(on: db)
            .filter(.path([.string(column)], schema: AuditEvent.schema), .equal, .bind(value))
            .count()
    }
}
