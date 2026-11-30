enum RemovalStatus: String, Codable, Sendable, CaseIterable {
    case collecting, waiting, voting, expired, failed, done

    static let active: [RemovalStatus] = [.collecting, .waiting, .voting]

    var isActive: Bool { Self.active.contains(self) }

    var label: String {
        switch self {
        case .collecting: "Collecting support"
        case .waiting: "Waiting"
        case .voting: "Voting"
        case .expired: "Expired"
        case .failed: "Failed"
        case .done: "Done"
        }
    }
}
