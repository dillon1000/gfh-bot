import DiscordBM
import Fluent
import Foundation

extension PollService {
    func tick(now: Date = Date()) async throws {
        let due = try await Poll.query(on: db).filter(\.$status == .open).filter(\.$closesAt <= now).all()
        for poll in due {
            do {
                try await close(poll, now: now)
            } catch {
                bot.logger.report(error: error)
            }
        }
        try await redrawDirty(now: now)
        let reminders = try await PollReminder.query(on: db).filter(\.$sent == false).filter(\.$fireAt <= now).with(\.$poll).all()
        for reminder in reminders {
            reminder.sent = true
            try await reminder.save(on: db)
            let poll = reminder.poll
            guard poll.isOpen else { continue }
            let mentions = Payloads.AllowedMentions(parse: [], roles: poll.reminderRole.map { [RoleSnowflake($0)] } ?? [])
            do {
                try await bot.send(ChannelSnowflake(poll.channelId), PollView.reminder(poll, url: url(poll)), mentions: mentions)
            } catch {
                bot.logger.report(error: error)
            }
        }
    }
}
