@testable import App
import Testing

@Test func removalRevokesOnlyTargetInvites() {
    let invites: [(code: String, inviter: String?)] = [("a", "1"), ("b", "2"), ("c", nil), ("d", "1")]
    #expect(RemovalInvites.codes(invites, createdBy: "1") == ["a", "d"])
}
