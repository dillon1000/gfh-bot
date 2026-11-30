actor BotIdentity {
    static let shared = BotIdentity()

    private(set) var id: String?

    func set(_ id: String) { self.id = id }
}
