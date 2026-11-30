import DiscordBM
import Foundation

enum PollWizardView {
    static func message(_ draft: PollDraft, error: String? = nil, now: Date = Date()) -> UIMessage {
        let issue = PollWizardFlow.issue(draft.step, draft.config, now: now)
        var children = [UI.text(header(draft)), UI.separator()]
        children += body(draft, now: now)
        if let error {
            children.append(UI.text("-# ⚠️ \(error)"))
        } else if let issue {
            children.append(UI.text("-# \(issue)"))
        }
        children.append(UI.separator())
        children.append(nav(draft, valid: issue == nil))
        return [UI.container(children, accent: error == nil ? UI.accent : UI.warning)]
    }

    private static func header(_ draft: PollDraft) -> String {
        let (index, count) = PollWizardFlow.position(draft.step, draft.config.mode)
        let progress = draft.typed ? "\(index)/\(count)" : "\(index)"
        return "### Step \(progress) · \(draft.step.title)"
    }

    private static func body(_ draft: PollDraft, now: Date) -> [UIComponent] {
        switch draft.step {
        case .type: PollTypePage.body(draft)
        case .question: PollQuestionPage.body(draft.config)
        case .voting: PollVotingPage.body(draft.config)
        case .rules: PollRulesPage.body(draft.config)
        case .schedule: PollSchedulePage.body(draft.config, now: now)
        case .post: PollPostPage.body(draft.config)
        }
    }

    private static func nav(_ draft: PollDraft, valid: Bool) -> UIComponent {
        let id = PollWizardUI.id
        var buttons: [UIComponent] = []
        if PollWizardFlow.previous(draft.step, draft.config.mode) != nil { buttons.append(UI.button("Back", id("back"))) }
        if draft.step == .post {
            buttons.append(UI.button("Post", id("post"), style: .success, disabled: !valid))
        } else if draft.typed {
            buttons.append(UI.button("Next", id("next"), style: .primary, disabled: !valid))
        }
        buttons.append(UI.button("Cancel", id("cancel"), style: .danger))
        return UI.row(buttons)
    }
}
