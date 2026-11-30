enum Eligibility {
    static func canVote(roles: [String], allowed: [String], blocked: [String]) -> Bool {
        let held = Set(roles)
        if !held.isDisjoint(with: blocked) { return false }
        return allowed.isEmpty || !held.isDisjoint(with: allowed)
    }
}
