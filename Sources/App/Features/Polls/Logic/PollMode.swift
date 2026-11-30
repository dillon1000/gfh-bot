enum PollMode: String, Codable, Sendable, CaseIterable {
    case single, multi, freeform

    var label: String {
        switch self {
        case .single: "Single"
        case .multi: "Multi"
        case .freeform: "Freeform"
        }
    }
}

enum PollStatus: String, Codable, Sendable {
    case open, closed, cancelled
}
