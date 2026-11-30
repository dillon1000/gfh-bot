enum Features {
    static var all: [any Feature] {
        [
            PollsFeature(),
            RemovalsFeature(),
            MarketsFeature(),
            AuditLog(),
            ReactionRoles(),
            StarboardFeature(),
        ]
    }
}
