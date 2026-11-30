enum RemovalInvites {
    static func codes(_ invites: [(code: String, inviter: String?)], createdBy user: String) -> [String] {
        invites.filter { $0.inviter == user }.map(\.code)
    }
}
