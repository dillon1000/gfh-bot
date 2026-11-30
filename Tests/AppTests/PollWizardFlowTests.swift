@testable import App
import Foundation
import Testing

@Suite struct PollWizardFlowTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    func ready(_ mode: PollMode = .single) -> PollConfig {
        var config = PollConfig()
        config.mode = mode
        config.question = "Lunch?"
        if mode != .freeform { config.choices = [PollChoice(label: "Pizza"), PollChoice(label: "Tacos")] }
        config.channel = "1"
        return config
    }

    @Test func stepsDependOnType() {
        #expect(PollWizardFlow.steps(.single) == [.type, .question, .voting, .rules, .schedule, .post])
        #expect(PollWizardFlow.steps(.multi).count == 6)
        #expect(PollWizardFlow.steps(.freeform) == [.type, .question, .voting, .schedule, .post])
        #expect(PollWizardFlow.position(.schedule, .single) == (5, 6))
        #expect(PollWizardFlow.position(.schedule, .freeform) == (4, 5))
    }

    @Test func navigates() {
        #expect(PollWizardFlow.next(.type, .single) == .question)
        #expect(PollWizardFlow.next(.voting, .single) == .rules)
        #expect(PollWizardFlow.next(.voting, .freeform) == .schedule)
        #expect(PollWizardFlow.previous(.schedule, .freeform) == .voting)
        #expect(PollWizardFlow.previous(.type, .single) == nil)
        #expect(PollWizardFlow.next(.post, .multi) == nil)
        #expect(PollWizardFlow.next(.rules, .freeform) == .schedule)
    }

    @Test func questionValidity() {
        var config = ready()
        #expect(PollWizardFlow.issue(.question, config, now: now) == nil)
        config.choices = [PollChoice(label: "Only")]
        #expect(PollWizardFlow.issue(.question, config, now: now) == "Add 2+ choices.")
        config.question = " "
        #expect(PollWizardFlow.issue(.question, config, now: now) == "Add a question.")
        #expect(PollWizardFlow.issue(.question, ready(.freeform), now: now) == nil)
        config = ready()
        config.choices = (1...25).map { PollChoice(label: "\($0)") }
        config.allowOther = true
        #expect(PollWizardFlow.issue(.question, config, now: now) == "Max 25 options.")
    }

    @Test func otherSteps() {
        var config = ready()
        config.allowedRoles = ["1"]
        config.blockedRoles = ["1"]
        #expect(PollWizardFlow.issue(.voting, config, now: now) != nil)
        config = ready()
        config.thresholdChoice = 5
        #expect(PollWizardFlow.issue(.rules, config, now: now) == "Bad pass choice.")
        config = ready()
        config.close = "nope"
        #expect(PollWizardFlow.issue(.schedule, config, now: now) != nil)
        config.close = "2h"
        config.reminders = [600]
        #expect(PollWizardFlow.issue(.schedule, config, now: now) == "Pick a ping role.")
        config.reminderRole = "9"
        #expect(PollWizardFlow.issue(.schedule, config, now: now) == nil)
    }

    @Test func postNeedsEverything() {
        #expect(PollWizardFlow.issue(.post, ready(), now: now) == nil)
        #expect(PollWizardFlow.issue(.post, ready(.freeform), now: now) == nil)
        var config = ready()
        config.channel = nil
        #expect(PollWizardFlow.issue(.post, config, now: now) == "Pick a channel.")
        config = ready()
        config.question = ""
        #expect(PollWizardFlow.issue(.post, config, now: now) == "Add a question.")
    }

    @Test func freeformDropsChoiceRules() {
        var config = ready()
        config.quorum = 3
        config.threshold = 60
        config.thresholdChoice = 1
        config.allowOther = true
        PollWizardFlow.apply(.freeform, to: &config)
        #expect(config.quorum == nil && config.threshold == nil && config.thresholdChoice == nil)
        #expect(config.choices.count == 2)
        let posted = PollWizardFlow.postable(config)
        #expect(posted.choices.isEmpty && !posted.allowOther)
        #expect(PollWizardFlow.postable(ready()) == ready())
    }
}
