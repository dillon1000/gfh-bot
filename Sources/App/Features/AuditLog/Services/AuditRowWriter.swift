import Fluent
import Logging

enum AuditRowWriter {
    static let maxBinds = 30_000
    static let maxRows = 500

    static func write(_ rows: [AuditRow], on db: any Database, logger: Logger, columns registry: AuditColumns = .shared) async {
        let flattened = rows.map { ($0, AuditFlattener.fields($0.payload)) }
        let columns = await registry.columns(for: flattened.flatMap(\.1), on: db, logger: logger)
        let inputs = flattened.map { input($0, $1, columns) }
        for chunk in chunks(inputs) {
            do {
                try await insert(chunk, on: db)
            } catch {
                logger.warning("Audit insert of \(chunk.count) rows failed: \(String(reflecting: error))")
            }
        }
    }

    static func input(_ row: AuditRow, _ fields: [AuditField], _ columns: [String: String]) -> [FieldKey: DatabaseQuery.Value] {
        var values: [FieldKey: DatabaseQuery.Value] = [
            .id: .bind(row.id),
            "name": .bind(row.name),
            "guild_id": row.meta.guildId.map { .bind($0) } ?? .null,
            "channel_id": row.meta.channelId.map { .bind($0) } ?? .null,
            "user_id": row.meta.userId.map { .bind($0) } ?? .null,
            "payload": .bind(row.payload),
            "received_at": .bind(row.receivedAt),
        ]
        for field in fields {
            guard let column = columns[field.key] else { continue }
            values[.string(column)] = field.value.map { .bind($0) } ?? .null
        }
        return values
    }

    static func chunks(_ inputs: [[FieldKey: DatabaseQuery.Value]]) -> [[[FieldKey: DatabaseQuery.Value]]] {
        var result: [[[FieldKey: DatabaseQuery.Value]]] = []
        var current: [[FieldKey: DatabaseQuery.Value]] = []
        var keys: Set<FieldKey> = []
        for input in inputs {
            let merged = keys.union(input.keys)
            if !current.isEmpty, current.count >= maxRows || merged.count * (current.count + 1) > maxBinds {
                result.append(current)
                current = []
                keys = []
            }
            current.append(input)
            keys.formUnion(input.keys)
        }
        if !current.isEmpty { result.append(current) }
        return result
    }

    private static func insert(_ chunk: [[FieldKey: DatabaseQuery.Value]], on db: any Database) async throws {
        let keys = Set(chunk.flatMap(\.keys)).sorted { $0.description < $1.description }
        let builder = AuditEvent.query(on: db)
        builder.query.action = .create
        builder.query.fields = keys.map { .path([$0], schema: AuditEvent.schema) }
        builder.query.input = chunk.map { values in
            .dictionary(keys.reduce(into: values) { if $0[$1] == nil { $0[$1] = .null } })
        }
        try await builder.run()
    }
}
