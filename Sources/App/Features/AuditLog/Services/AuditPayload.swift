enum AuditPayload {
    static func clean(_ payload: [String: JSONValue]) -> [String: JSONValue] {
        payload.filter { $0.key != "token" }.mapValues(clean)
    }

    private static func clean(_ value: JSONValue) -> JSONValue {
        switch value {
        case let .object(dict): .object(clean(dict))
        case let .array(items): .array(items.map(clean))
        default: value
        }
    }
}
