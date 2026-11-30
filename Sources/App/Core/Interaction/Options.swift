import DiscordBM

extension Interaction.ApplicationCommand {
    var subcommand: Option? {
        options?.first { $0.type == .subCommand || $0.type == .subCommandGroup }
    }

    var leafOptions: [Option] {
        var current = options ?? []
        while let next = current.first(where: { $0.type == .subCommand || $0.type == .subCommandGroup }) {
            current = next.options ?? []
        }
        return current
    }

    var path: [String] {
        var names: [String] = []
        var current = options ?? []
        while let next = current.first(where: { $0.type == .subCommand || $0.type == .subCommandGroup }) {
            names.append(next.name)
            current = next.options ?? []
        }
        return names
    }

    var focused: Option? { leafOptions.first { $0.focused == true } }

    func string(_ name: String) -> String? {
        guard let value = leafOptions.first(where: { $0.name == name })?.value else { return nil }
        switch value {
        case let .string(s): return s
        case let .int(i): return String(i)
        case let .double(d): return String(d)
        case let .bool(b): return String(b)
        }
    }

    func int(_ name: String) -> Int? {
        guard let value = leafOptions.first(where: { $0.name == name })?.value else { return nil }
        switch value {
        case let .int(i): return i
        case let .double(d): return Int(d)
        case let .string(s): return Int(s)
        case .bool: return nil
        }
    }

    func double(_ name: String) -> Double? {
        guard let value = leafOptions.first(where: { $0.name == name })?.value else { return nil }
        switch value {
        case let .int(i): return Double(i)
        case let .double(d): return d
        case let .string(s): return Double(s)
        case .bool: return nil
        }
    }

    func bool(_ name: String) -> Bool? {
        guard case let .bool(b) = leafOptions.first(where: { $0.name == name })?.value else { return nil }
        return b
    }

    func requireString(_ name: String) throws -> String {
        guard let value = string(name) else { throw UserError("Missing \(name).") }
        return value
    }
}

extension Interaction.ModalSubmit {
    func value(_ customId: String) -> String? {
        switch components.component(customId: customId) {
        case let .textInput(input): return input.value.flatMap { $0.isEmpty ? nil : $0 }
        case let .stringSelect(select): return select.values?.first
        default: return nil
        }
    }

    func values(_ customId: String) -> [String] {
        switch components.component(customId: customId) {
        case let .stringSelect(select): return select.values ?? []
        case let .roleSelect(select), let .userSelect(select), let .mentionableSelect(select): return select.values ?? []
        case let .channelSelect(select): return select.values ?? []
        default: return []
        }
    }
}
