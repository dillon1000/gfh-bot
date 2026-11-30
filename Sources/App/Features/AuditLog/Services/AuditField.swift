struct AuditField: Sendable, Equatable {
    let path: [String]
    let value: String?

    var key: String { path.joined(separator: ".") }
}
