@testable import App
import Foundation
import Testing

@Test func memberChangesListNickRolesAndTimeout() {
    let now = Date(timeIntervalSince1970: 1000)
    let old = AuditCache.Member(nick: "a", roles: ["1", "2"], timeoutUntil: nil)
    let new = AuditCache.Member(nick: "b", roles: ["2", "3"], timeoutUntil: Date(timeIntervalSince1970: 2000))
    #expect(MemberChanges.lines(old: old, new: new, now: now) == [
        "Nick: a → b", "+ <@&3>", "− <@&1>", "Timed out until <t:2000:R>",
    ])
}

@Test func memberChangesDetectTimeoutRemoval() {
    let now = Date(timeIntervalSince1970: 1000)
    let old = AuditCache.Member(nick: nil, roles: [], timeoutUntil: Date(timeIntervalSince1970: 2000))
    let new = AuditCache.Member(nick: nil, roles: [], timeoutUntil: nil)
    #expect(MemberChanges.lines(old: old, new: new, now: now) == ["Timeout removed"])
    #expect(MemberChanges.lines(old: new, new: new, now: now).isEmpty)
}

@Test func memberChangesWithoutHistoryShowRoles() {
    let new = AuditCache.Member(nick: nil, roles: ["5"], timeoutUntil: nil)
    #expect(MemberChanges.lines(old: nil, new: new) == ["Roles: <@&5>"])
}

@Test func voiceChangesDescribeTransitions() {
    #expect(VoiceChange.describe(old: nil, new: "1", muted: false, deafened: false) == "joined <#1>")
    #expect(VoiceChange.describe(old: "1", new: nil, muted: false, deafened: false) == "left <#1>")
    #expect(VoiceChange.describe(old: "1", new: "2", muted: false, deafened: false) == "moved <#1> → <#2>")
    #expect(VoiceChange.describe(old: "1", new: "1", muted: true, deafened: false) == "muted")
    #expect(VoiceChange.describe(old: "1", new: "1", muted: true, deafened: true) == "deafened")
}

@Test func textHelpers() {
    #expect(AuditText.quote("a\nb") == "> a\n> b")
    #expect(AuditText.quote("") == "> *empty*")
    #expect(AuditText.truncate("abcdef", 4) == "abc…")
    #expect(AuditText.diff(["1", "2"], ["2", "3"]) == (["3"], ["1"]))
    #expect(AuditText.created("175928847299117063") == Date(timeIntervalSince1970: 1_462_015_105.796))
}
