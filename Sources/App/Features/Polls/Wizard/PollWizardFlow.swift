import Foundation

enum PollWizardFlow {
    static func steps(_ mode: PollMode) -> [PollWizardStep] {
        mode == .freeform ? PollWizardStep.allCases.filter { $0 != .rules } : PollWizardStep.allCases
    }

    static func position(_ step: PollWizardStep, _ mode: PollMode) -> (index: Int, count: Int) {
        let steps = steps(mode)
        return ((steps.firstIndex(of: step) ?? 0) + 1, steps.count)
    }

    static func next(_ step: PollWizardStep, _ mode: PollMode) -> PollWizardStep? {
        steps(mode).first { order($0) > order(step) }
    }

    static func previous(_ step: PollWizardStep, _ mode: PollMode) -> PollWizardStep? {
        steps(mode).last { order($0) < order(step) }
    }

    static func issue(_ step: PollWizardStep, _ config: PollConfig, now: Date) -> String? {
        do {
            try check(step, config, now: now)
            return nil
        } catch let error as UserError {
            return error.message
        } catch {
            return "Invalid."
        }
    }

    static func check(_ step: PollWizardStep, _ config: PollConfig, now: Date) throws {
        switch step {
        case .type:
            return
        case .question:
            if config.question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { throw UserError("Add a question.") }
            guard config.mode != .freeform else { return }
            if config.choices.count < 2 { throw UserError("Add 2+ choices.") }
            if config.optionCount > PollConfig.maxChoices { throw UserError("Max 25 options.") }
        case .voting:
            if !Set(config.allowedRoles).isDisjoint(with: config.blockedRoles) { throw UserError("Role both allowed and blocked.") }
        case .rules:
            if let quorum = config.quorum, quorum < 1 { throw UserError("Quorum 1+.") }
            if let threshold = config.threshold, !(threshold > 0 && threshold <= 100) { throw UserError("Pass 1–100%.") }
            if let index = config.thresholdChoice, !config.choices.indices.contains(index) { throw UserError("Bad pass choice.") }
        case .schedule:
            _ = try PollService.closeDate(config.close, now: now)
            if !config.reminders.isEmpty, config.reminderRole == nil { throw UserError("Pick a ping role.") }
        case .post:
            for step in steps(config.mode) where step != .post { try check(step, config, now: now) }
            try postable(config).validate()
        }
    }

    static func apply(_ mode: PollMode, to config: inout PollConfig) {
        config.mode = mode
        guard mode == .freeform else { return }
        config.quorum = nil
        config.threshold = nil
        config.thresholdChoice = nil
    }

    static func postable(_ config: PollConfig) -> PollConfig {
        guard config.mode == .freeform else { return config }
        var config = config
        config.choices = []
        config.allowOther = false
        return config
    }

    private static func order(_ step: PollWizardStep) -> Int {
        PollWizardStep.allCases.firstIndex(of: step) ?? 0
    }
}
