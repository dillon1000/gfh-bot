enum PollWizardStep: String, Codable, Sendable, CaseIterable {
    case type, question, voting, rules, schedule, post

    var title: String { rawValue.prefix(1).uppercased() + rawValue.dropFirst() }
}
