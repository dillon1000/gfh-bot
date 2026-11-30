struct CustomID: Sendable, Equatable {
    let prefix: String
    let action: String
    let args: [String]

    init(_ prefix: String, _ action: String, _ args: [String] = []) {
        self.prefix = prefix
        self.action = action
        self.args = args
    }

    init?(_ raw: String) {
        let parts = raw.split(separator: ":", omittingEmptySubsequences: false).map(String.init)
        guard parts.count >= 2 else { return nil }
        prefix = parts[0]
        action = parts[1]
        args = Array(parts.dropFirst(2))
    }

    var raw: String { ([prefix, action] + args).joined(separator: ":") }

    subscript(_ index: Int) -> String? { args.indices.contains(index) ? args[index] : nil }
}
