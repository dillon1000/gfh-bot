import Fluent
import Logging

actor AuditColumns {
    static let shared = AuditColumns()
    static let limit = 1400
    static let baseColumns = 7

    private var byPath: [String: String] = [:]
    private var used: Set<String> = []
    private var loaded = false
    private var capped = false

    func load(on db: any Database) async throws {
        guard !loaded else { return }
        for row in try await AuditColumn.query(on: db).all() {
            byPath[row.path] = row.column
            used.insert(row.column)
        }
        loaded = true
    }

    func columns(for fields: [AuditField], on db: any Database, logger: Logger) async -> [String: String] {
        do {
            try await load(on: db)
        } catch {
            logger.report(error: error)
            return [:]
        }
        for field in fields where byPath[field.key] == nil {
            await add(field, on: db, logger: logger)
        }
        return byPath
    }

    private func add(_ field: AuditField, on db: any Database, logger: Logger) async {
        guard !capped else { return }
        guard byPath.count + Self.baseColumns < Self.limit else {
            capped = true
            logger.warning("Audit column cap reached at \(byPath.count) fields; new fields stay in payload only")
            return
        }
        let column = AuditColumnName.make(field.path)
        guard !used.contains(column) else {
            logger.warning("Audit column \(column) already used; skipping \(field.key)")
            byPath[field.key] = nil
            return
        }
        do {
            try await db.schema(AuditEvent.schema).field(.string(column), .string).update()
        } catch where Self.isDuplicateColumn(error) {
        } catch {
            logger.warning("Audit column \(column) failed: \(String(reflecting: error))")
            return
        }
        do {
            try await AuditColumn(path: field.key, column: column).create(on: db)
        } catch let error as any DatabaseError where error.isConstraintFailure {
        } catch {
            logger.report(error: error)
        }
        byPath[field.key] = column
        used.insert(column)
    }

    static func isDuplicateColumn(_ error: any Error) -> Bool {
        let text = String(reflecting: error)
        return text.contains("42701") || text.contains("already exists")
    }
}
