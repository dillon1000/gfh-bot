enum AuditFlattener {
    static func fields(_ payload: [String: JSONValue]) -> [AuditField] {
        payload.keys.sorted().flatMap { fields(payload[$0]!, path: [$0]) }
    }

    private static func fields(_ value: JSONValue, path: [String]) -> [AuditField] {
        switch value {
        case let .object(dict) where !dict.isEmpty:
            dict.keys.sorted().flatMap { fields(dict[$0]!, path: path + [$0]) }
        case .object, .array:
            [AuditField(path: path, value: AuditJSON.compact(value))]
        case let .string(text):
            [AuditField(path: path, value: text)]
        case let .number(number):
            [AuditField(path: path, value: AuditJSON.scalar(number))]
        case let .bool(flag):
            [AuditField(path: path, value: String(flag))]
        case .null:
            [AuditField(path: path, value: nil)]
        }
    }
}
