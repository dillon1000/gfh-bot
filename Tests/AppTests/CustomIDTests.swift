@testable import App
import Testing

@Test func customIdRoundTrips() {
    let id = CustomID("poll", "vote", ["abc", "1"])
    #expect(CustomID(id.raw) == id)
    #expect(id[1] == "1")
    #expect(id[2] == nil)
}
