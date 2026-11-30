import DiscordBM

struct ThreadPatch: Sendable, Encodable, ValidatablePayload {
    var name: String?
    var applied_tags: [ForumTagSnowflake]?
    var locked: Bool?

    func validate() -> [ValidationFailure] {
        return []
    }
}
