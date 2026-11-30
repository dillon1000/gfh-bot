import Fluent
import Foundation

final class AuditColumn: Model, @unchecked Sendable {
    static let schema = "audit_columns"

    @ID(key: .id) var id: UUID?
    @Field(key: "path") var path: String
    @Field(key: "column") var column: String
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?

    init() {}

    init(path: String, column: String) {
        self.path = path
        self.column = column
    }
}
