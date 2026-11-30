import Foundation

struct PollConfig: Codable, Sendable, Equatable {
    static let maxChoices = 25

    var mode: PollMode = .single
    var question = ""
    var details: String?
    var choices: [PollChoice] = []
    var allowOther = false
    var anonymous = false
    var hideResults = false
    var allowedRoles: [String] = []
    var blockedRoles: [String] = []
    var quorum: Int?
    var threshold: Double?
    var thresholdChoice: Int?
    var close = "1d"
    var reminders: [Int] = []
    var reminderRole: String?
    var thread = false
    var channel: String?

    var optionCount: Int { choices.count + (allowOther ? 1 : 0) }

    func validate() throws {
        if question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { throw UserError("Question required.") }
        if mode != .freeform {
            if choices.count < 2 { throw UserError("Add 2+ choices.") }
            if optionCount > Self.maxChoices { throw UserError("Max 25 options.") }
            if let thresholdChoice, !choices.indices.contains(thresholdChoice) { throw UserError("Bad pass choice.") }
        } else if threshold != nil {
            throw UserError("No threshold for freeform.")
        }
        if let threshold, !(threshold > 0 && threshold <= 100) { throw UserError("Threshold 1–100.") }
        if let quorum, quorum < 1 { throw UserError("Quorum 1+.") }
        if !Set(allowedRoles).isDisjoint(with: blockedRoles) { throw UserError("Role both allowed and blocked.") }
        if !reminders.isEmpty, reminderRole == nil { throw UserError("Pick reminder role.") }
        if channel == nil { throw UserError("Pick a channel.") }
    }

    var rule: OutcomeRule { OutcomeRule(quorum: quorum, threshold: threshold, thresholdChoice: thresholdChoice) }
}
