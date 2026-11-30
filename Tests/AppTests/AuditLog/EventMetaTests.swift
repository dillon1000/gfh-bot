@testable import App
import Foundation
import Testing

private func object(_ json: String) throws -> [String: JSONValue] {
    guard case let .object(dict) = try JSONDecoder().decode(JSONValue.self, from: Data(json.utf8)) else { return [:] }
    return dict
}

@Test func metaReadsTopLevelIds() throws {
    let meta = EventMeta(name: "TYPING_START", payload: try object(#"{"guild_id":"1","channel_id":"2","user_id":"3","timestamp":5}"#))
    #expect(meta == EventMeta(guildId: "1", channelId: "2", userId: "3"))
}

@Test func metaReadsNestedUser() throws {
    let message = EventMeta(name: "MESSAGE_CREATE", payload: try object(#"{"channel_id":"2","author":{"id":"7"}}"#))
    #expect(message.userId == "7")
    #expect(message.guildId == nil)
    let member = EventMeta(name: "GUILD_MEMBER_ADD", payload: try object(#"{"guild_id":"1","user":{"id":"8"}}"#))
    #expect(member.userId == "8")
}

@Test func metaUsesIdForChannelAndGuildEvents() throws {
    let channel = EventMeta(name: "CHANNEL_UPDATE", payload: try object(#"{"id":"4","guild_id":"1"}"#))
    #expect(channel.channelId == "4")
    let guild = EventMeta(name: "GUILD_UPDATE", payload: try object(#"{"id":"1"}"#))
    #expect(guild.guildId == "1")
    let role = EventMeta(name: "MESSAGE_DELETE", payload: try object(#"{"id":"9","channel_id":"2"}"#))
    #expect(role.channelId == "2")
}

@Test func jsonValueRoundTripsAndStripsNul() throws {
    let value = try JSONDecoder().decode(JSONValue.self, from: Data(#"{"a":[1,true,null,"x\u0000y"],"b":{"c":"d"}}"#.utf8))
    #expect(value["a"] == .array([.number(1), .bool(true), .null, .string("xy")]))
    let again = try JSONDecoder().decode(JSONValue.self, from: JSONEncoder().encode(value))
    #expect(again == value)
}

@Test func encodesAnyPayloadToObject() {
    struct Sample: Encodable { let guild_id = "1"; let count = 2 }
    #expect(JSONValue.object(encoding: Sample()) == ["guild_id": .string("1"), "count": .number(2)])
}

@Test func retentionParsesPositiveDays() {
    #expect(RetentionPolicy.days("30") == 30)
    #expect(RetentionPolicy.days(" 7 ") == 7)
    #expect(RetentionPolicy.days("0") == nil)
    #expect(RetentionPolicy.days("x") == nil)
    #expect(RetentionPolicy.days(nil) == nil)
    let now = Date(timeIntervalSince1970: 1_000_000)
    #expect(RetentionPolicy.cutoff(days: 1, now: now) == Date(timeIntervalSince1970: 1_000_000 - 86400))
}
