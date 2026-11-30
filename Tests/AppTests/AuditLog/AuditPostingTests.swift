@testable import App
import DiscordBM
import Foundation
import Testing

@Test func titlesAreShortDottedNames() {
    #expect(AuditEventTitle.make("MESSAGE_REACTION_ADD") == "reaction.add")
    #expect(AuditEventTitle.make("MESSAGE_REACTION_REMOVE_ALL") == "reaction.remove.all")
    #expect(AuditEventTitle.make("MESSAGE_CREATE") == "message.create")
    #expect(AuditEventTitle.make("GUILD_MEMBER_UPDATE") == "member.update")
    #expect(AuditEventTitle.make("GUILD_MEMBERS_CHUNK") == "guild.members.chunk")
    #expect(AuditEventTitle.make("PRESENCE_UPDATE") == "presence.update")
    #expect(AuditEventTitle.make("TYPING_START") == "typing.start")
    #expect(AuditEventTitle.make("OP_11") == "heartbeat.ack")
    #expect(AuditEventTitle.make("OP_42") == "op.42")
}

@Test func bucketsSplitNoisyFromMain() {
    for name in ["TYPING_START", "PRESENCE_UPDATE", "VOICE_STATE_UPDATE", "MESSAGE_REACTION_ADD", "OP_11", "READY"] {
        #expect(AuditBucket(name: name) == .noisy)
    }
    for name in ["MESSAGE_CREATE", "MESSAGE_DELETE", "GUILD_MEMBER_UPDATE", "INTERACTION_CREATE", "GUILD_BAN_ADD"] {
        #expect(AuditBucket(name: name) == .main)
    }
}

@Test func tokensAreStrippedEverywhere() {
    let payload = AuditSample.object(#"{"token":"a","id":"1","data":{"token":"b","x":[{"token":"c","y":1}]}}"#)
    #expect(AuditJSON.compact(.object(AuditPayload.clean(payload))) == #"{"data":{"x":[{"y":1}]},"id":"1"}"#)
}

@Test func selfFilterSkipsOwnEventsAndBotPostsInLogChannels() {
    let logs: Set<String> = ["10", "11"]
    let own = AuditSample.object(#"{"channel_id":"5","author":{"id":"99","bot":true}}"#)
    #expect(AuditSelfFilter.skip(payload: own, channelId: "5", botId: "99", logChannels: logs))
    let unknownBot = AuditSample.object(#"{"channel_id":"10","author":{"id":"99","bot":true}}"#)
    #expect(AuditSelfFilter.skip(payload: unknownBot, channelId: "10", botId: nil, logChannels: logs))
    let otherBot = AuditSample.object(#"{"channel_id":"5","author":{"id":"7","bot":true}}"#)
    #expect(!AuditSelfFilter.skip(payload: otherBot, channelId: "5", botId: "99", logChannels: logs))
    let human = AuditSample.object(#"{"channel_id":"10","user_id":"3","message_author_id":"99"}"#)
    #expect(!AuditSelfFilter.skip(payload: human, channelId: "10", botId: "99", logChannels: logs))
}

@Test func prettyJSONSortsKeysAndKeepsIntegers() {
    let json = AuditJSON.pretty(AuditSample.object(AuditSample.reaction))
    #expect(json.contains(#""type" : 0"#))
    #expect(json.contains(#""burst" : false"#))
    #expect(json.contains("❤️"))
    let keys = json.split(separator: "\n").filter { $0.hasPrefix("  \"") }.map { $0.split(separator: "\"")[1] }
    #expect(keys == keys.sorted())
}

@Test func viewFitsSmallPayloadWithoutFile() {
    let occurred = Date(timeIntervalSince1970: 1_764_522_000)
    let json = AuditJSON.pretty(AuditSample.object(AuditSample.reaction))
    let post = AuditEventView.post(title: "reaction.add", bucket: .noisy, json: json, occurred: occurred)
    #expect(post.files.isEmpty)
    let texts = texts(post)
    #expect(texts.first == "**reaction.add**")
    #expect(texts[1] == "```json\n" + json + "\n```")
    #expect(Array(texts.suffix(3)) == ["**Bucket**\nnoisy", "**Source**\ngateway", "**Occurred**\n<t:1764522000:F>"])
}

@Test func viewTruncatesLargePayloadAndAttachesFile() {
    let big = AuditJSON.pretty(["content": .string(String(repeating: "x", count: 50)), "items": .array((0 ..< 1000).map { .number(Double($0)) })])
    let post = AuditEventView.post(title: "message.create", bucket: .main, json: big, occurred: Date())
    #expect(post.files.map(\.filename) == ["message.create.json"])
    let total = texts(post).reduce(0) { $0 + $1.utf16.count }
    #expect(total <= AuditEventView.limit)
    #expect(texts(post)[1].hasSuffix("…\n```"))
}

@Test func viewNeutralizesFencesInsidePayload() {
    let json = AuditJSON.pretty(["content": .string("```swift\nx\n```")])
    let post = AuditEventView.post(title: "message.create", bucket: .main, json: json, occurred: Date())
    let block = texts(post)[1]
    #expect(block.components(separatedBy: "```").count == 3)
}

private func texts(_ post: AuditPost) -> [String] {
    guard case let .container(container)? = post.message.first?.components.first else { return [] }
    return container.components.compactMap {
        if case let .textDisplay(text) = $0 { return text.content }
        return nil
    }
}
