@testable import App
import Testing

@Test func routesHumanEventsToMain() {
    #expect(EventRoute(name: "MESSAGE_DELETE") == .main)
    #expect(EventRoute(name: "GUILD_BAN_ADD") == .main)
    #expect(EventRoute(name: "GUILD_MEMBER_UPDATE") == .main)
}

@Test func routesChattyEventsToNoisy() {
    #expect(EventRoute(name: "TYPING_START") == .noisy)
    #expect(EventRoute(name: "PRESENCE_UPDATE") == .noisy)
    #expect(EventRoute(name: "VOICE_STATE_UPDATE") == .noisy)
    #expect(EventRoute(name: "MESSAGE_REACTION_ADD") == .noisy)
}

@Test func skipsUnloggedEvents() {
    #expect(EventRoute(name: "MESSAGE_CREATE") == .skip)
    #expect(EventRoute(name: "READY") == .skip)
    #expect(EventRoute(name: "INTERACTION_CREATE") == .skip)
}

@Test func routeSetsDoNotOverlap() {
    #expect(EventRoute.mainEvents.isDisjoint(with: EventRoute.noisyEvents))
}

@Test func selfFilterSkipsBotInLogChannels() {
    let logs: Set<String> = ["10", "11"]
    #expect(SelfFilter.shouldSkip(channelId: "10", userId: "99", logChannels: logs, botId: "99"))
    #expect(SelfFilter.shouldSkip(channelId: "11", userId: nil, logChannels: logs, botId: "99"))
    #expect(!SelfFilter.shouldSkip(channelId: "10", userId: "5", logChannels: logs, botId: "99"))
    #expect(!SelfFilter.shouldSkip(channelId: "12", userId: "99", logChannels: logs, botId: "99"))
    #expect(!SelfFilter.shouldSkip(channelId: nil, userId: nil, logChannels: logs, botId: "99"))
}
