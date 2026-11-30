@testable import App
import Foundation
import Testing

@Suite struct PollTimeParserTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func durations() {
        #expect(TimeParser.duration("1h") == 3600)
        #expect(TimeParser.duration("2d") == 172_800)
        #expect(TimeParser.duration("1w") == 604_800)
        #expect(TimeParser.duration("1d12h") == 129_600)
        #expect(TimeParser.duration("1h 30m") == 5400)
        #expect(TimeParser.duration("90mins") == 5400)
        #expect(TimeParser.duration("10") == nil)
        #expect(TimeParser.duration("h") == nil)
        #expect(TimeParser.duration("1x") == nil)
        #expect(TimeParser.duration("") == nil)
        #expect(TimeParser.duration("0h") == nil)
    }

    @Test func durationLists() {
        #expect(TimeParser.durations("1h, 10m") == [3600, 600])
        #expect(TimeParser.durations("") == [])
        #expect(TimeParser.durations("1h, nope") == nil)
    }

    @Test func datesDefaultToUTC() {
        let date = TimeParser.date("2026-12-31 18:00")
        #expect(date == ISO8601DateFormatter().date(from: "2026-12-31T18:00:00Z"))
        #expect(TimeParser.date("2026-12-31") == ISO8601DateFormatter().date(from: "2026-12-31T00:00:00Z"))
        #expect(TimeParser.date("2026-12-31T18:00:30Z") == ISO8601DateFormatter().date(from: "2026-12-31T18:00:30Z"))
    }

    @Test func datesWithOffsets() {
        let expected = ISO8601DateFormatter().date(from: "2026-12-31T16:00:00Z")
        #expect(TimeParser.date("2026-12-31 18:00 +02:00") == expected)
        #expect(TimeParser.date("2026-12-31 18:00+0200") == expected)
        #expect(TimeParser.date("2026-12-31 18:00 UTC+2") == expected)
        #expect(TimeParser.date("2026-12-31 12:00 America/Chicago") == ISO8601DateFormatter().date(from: "2026-12-31T18:00:00Z"))
    }

    @Test func invalidDates() {
        #expect(TimeParser.date("2026-13-01 10:00") == nil)
        #expect(TimeParser.date("2026-02-30") == nil)
        #expect(TimeParser.date("2026-12-31 25:00") == nil)
        #expect(TimeParser.date("2026-12-31 18:00 Mars/Base") == nil)
        #expect(TimeParser.date("tomorrow") == nil)
    }

    @Test func timestamps() {
        #expect(TimeParser.timestamp("<t:1800000000:R>") == now)
        #expect(TimeParser.timestamp("<t:1800000000>") == now)
        #expect(TimeParser.timestamp("1800000000") == now)
        #expect(TimeParser.timestamp("12") == nil)
    }

    @Test func resolve() {
        #expect(TimeParser.resolve("1h", now: now) == now.addingTimeInterval(3600))
        #expect(TimeParser.resolve("<t:1800000000:f>", now: now) == now)
        #expect(TimeParser.resolve("garbage", now: now) == nil)
    }

    @Test func closeDateBounds() throws {
        #expect(throws: UserError.self) { try PollService.closeDate("2000-01-01", now: now) }
        #expect(throws: UserError.self) { try PollService.closeDate("30s", now: now) }
        #expect(throws: UserError.self) { try PollService.closeDate("60w", now: now) }
        #expect(try PollService.closeDate("1d", now: now) == now.addingTimeInterval(86400))
    }

    @Test func formatting() {
        #expect(TimeParser.format(129_600) == "1d12h")
        #expect(TimeParser.format(600) == "10m")
        #expect(TimeParser.stamp(ISO8601DateFormatter().date(from: "2026-12-31T18:05:00Z")!) == "2026-12-31 18:05")
    }
}
