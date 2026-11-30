import DiscordBM
import Foundation

enum RemovalView {
    static func request(_ request: RemovalRequest, supporters: [String], pollURL: String?) -> UIMessage {
        var children: [UIComponent] = [
            UI.text("## Removal request: <@\(request.targetId)>"),
            UI.text(detail(request, supporters: supporters)),
        ]
        var buttons: [UIComponent] = []
        if request.status == .collecting, let id = request.id?.uuidString {
            buttons.append(UI.button("Second", CustomID("remove", "second", [id]), style: .primary))
        }
        if let pollURL { buttons.append(UI.link("Vote", pollURL)) }
        if !buttons.isEmpty { children.append(UI.row(buttons)) }
        return [UI.container(children, accent: accent(request))]
    }

    static func status(_ request: RemovalRequest, supporters: [String], pollURL: String?) -> UIMessage {
        var children: [UIComponent] = [UI.text("### <@\(request.targetId)>"), UI.text(detail(request, supporters: supporters))]
        if let pollURL { children.append(UI.row([UI.link("Poll", pollURL)])) }
        return [UI.container(children, accent: accent(request))]
    }

    static func detail(_ request: RemovalRequest, supporters: [String]) -> String {
        let backers = supporters.map { "<@\($0)>" }.joined(separator: ", ")
        var lines = [
            "**Status** \(request.status.label)\(request.outcome.map { " · \($0.label)" } ?? "")",
            "**Support** \(supporters.count)/\(RemovalRules.supportersNeeded) · \(backers)",
            "**Vote in** <#\(request.voteChannelId)>",
        ]
        switch request.status {
        case .collecting: lines.append("-# Expires \(PollFormat.time(request.supportDeadline))")
        case .waiting:
            if let next = request.nextAttemptAt ?? request.voteAt { lines.append("-# Vote starts \(PollFormat.time(next))") }
        default: break
        }
        return lines.joined(separator: "\n")
    }

    static func accent(_ request: RemovalRequest) -> DiscordColor {
        switch request.status {
        case .collecting, .waiting: UI.warning
        case .voting: UI.accent
        case .expired, .failed: UI.danger
        case .done: request.outcome == .passed ? UI.success : UI.danger
        }
    }
}
