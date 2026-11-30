@testable import App
import Fluent
import FluentPostgresDriver
import Foundation
import Testing
import Vapor

@Suite(.enabled(if: ProcessInfo.processInfo.environment["TEST_DATABASE_URL"] != nil), .serialized)
struct PollPersistenceTests {
    @Test func roundTrips() async throws {
        let app = try await Application.make(.testing)
        do {
            try await run(app)
        } catch {
            try await app.asyncShutdown()
            throw error
        }
        try await app.asyncShutdown()
    }

    private func run(_ app: Application) async throws {
        var postgres = try SQLPostgresConfiguration(url: ProcessInfo.processInfo.environment["TEST_DATABASE_URL"] ?? "")
        postgres.coreConfiguration.tls = .disable
        app.databases.use(.postgres(configuration: postgres), as: .psql)
        app.migrations.add(PollsFeature().migrations)
        app.migrations.add(RemovalsFeature().migrations)
        try await app.autoRevert()
        try await app.autoMigrate()
        let db = app.db

        var config = PollConfig()
        config.question = "Lunch?"
        config.choices = [PollChoice(label: "Pizza", emoji: "🍕"), PollChoice(label: "Tacos", emoji: "<:taco:123>")]
        config.allowedRoles = ["r1"]
        config.reminders = [3600]
        config.reminderRole = "r2"
        config.threshold = 60
        config.thresholdChoice = 0
        config.channel = "c"
        let poll = Poll(config: config, guildId: "g", creatorId: "u", closesAt: Date().addingTimeInterval(-1))
        try await poll.save(on: db)

        let loaded = try #require(try await Poll.find(poll.id, on: db))
        #expect(loaded.choices == config.choices)
        #expect(loaded.allowedRoles == ["r1"])
        #expect(loaded.reminderOffsets == [3600])
        #expect(loaded.mode == .single)
        #expect(loaded.outcome == nil)

        let pollId = try poll.requireID()
        try await PollVote(pollId: pollId, userId: "v", ballot: Ballot(choices: [0, 1], other: "x")).create(on: db)
        try await PollVoteEvent(pollId: pollId, userId: "v", ballot: Ballot(choices: [0])).create(on: db)
        try await PollReminder(pollId: pollId, fireAt: Date()).create(on: db)
        let vote = try #require(try await PollVote.query(on: db).filter(\.$poll.$id == pollId).first())
        #expect(vote.ballot == Ballot(choices: [0, 1], other: "x"))
        #expect(try await PollVoteEvent.query(on: db).filter(\.$poll.$id == pollId).count() == 1)
        await #expect(throws: (any Error).self) {
            try await PollVote(pollId: pollId, userId: "v", ballot: Ballot(choices: [1])).create(on: db)
        }

        let due = try await Poll.query(on: db).filter(\.$status == .open).filter(\.$closesAt <= Date()).all()
        #expect(due.count == 1)
        loaded.status = .closed
        loaded.outcome = .failedQuorum
        try await loaded.save(on: db)
        #expect(try await Poll.find(poll.id, on: db)?.outcome == .failedQuorum)
        let reminders = try await PollReminder.query(on: db).filter(\.$sent == false).filter(\.$fireAt <= Date()).with(\.$poll).all()
        #expect(reminders.first?.poll.question == "Lunch?")

        try await RemovalSettings(guildId: "g", memberRoleId: "r", announceChannelId: "a").create(on: db)
        let request = RemovalRequest(guildId: "g", targetId: "t", targetName: "T", requesterId: "u", voteChannelId: "c", announceChannelId: "a", now: Date())
        try await request.create(on: db)
        try await RemovalSupport(requestId: request.requireID(), userId: "u").create(on: db)
        request.pollId = pollId
        request.status = .voting
        try await request.save(on: db)
        let active = try await RemovalRequest.query(on: db).filter(\.$guildId == "g").filter(\.$status ~~ RemovalStatus.active).all()
        #expect(active.count == 1)
        #expect(active.first?.pollId == pollId)
        try await app.autoRevert()
    }
}
