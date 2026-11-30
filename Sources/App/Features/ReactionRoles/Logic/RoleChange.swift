struct RoleChange: Equatable, Sendable {
    let add: [String]
    let remove: [String]
    let after: Set<String>

    static func compute(panel: [String], current: Set<String>, selected: [String], exclusive: Bool) -> RoleChange {
        let allowed = Set(panel)
        var seen = Set<String>()
        var wanted = selected.filter { allowed.contains($0) && seen.insert($0).inserted }
        if exclusive { wanted = Array(wanted.prefix(1)) }
        let wantedSet = Set(wanted)
        return RoleChange(
            add: panel.filter { wantedSet.contains($0) && !current.contains($0) },
            remove: panel.filter { current.contains($0) && !wantedSet.contains($0) },
            after: wantedSet
        )
    }

    func summary(labels: [String: String]) -> String {
        let parts = add.map { "+\(labels[$0] ?? $0)" } + remove.map { "\u{2212}\(labels[$0] ?? $0)" }
        return parts.isEmpty ? "No change." : parts.joined(separator: " ")
    }
}
