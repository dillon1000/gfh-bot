enum AuditEventTitle {
    static let prefixes: [(String, String)] = [
        ("MESSAGE_REACTION_", "REACTION_"),
        ("GUILD_MEMBER_", "MEMBER_"),
    ]

    static let opcodes: [String: String] = [
        "OP_1": "heartbeat",
        "OP_7": "reconnect",
        "OP_9": "invalid.session",
        "OP_10": "hello",
        "OP_11": "heartbeat.ack",
    ]

    static func make(_ name: String) -> String {
        if let opcode = opcodes[name] { return opcode }
        let renamed = prefixes.first { name.hasPrefix($0.0) }.map { $0.1 + name.dropFirst($0.0.count) } ?? name
        return renamed.lowercased().replacingOccurrences(of: "_", with: ".")
    }
}
