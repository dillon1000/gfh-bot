import DiscordBM
import Fluent

enum LeaderboardCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        let metric = data.string("by").flatMap(LeaderboardMetric.init(rawValue:)) ?? .networth
        let wallets = try await MarketWallet.query(on: ctx.db).filter(\.$guildID == guild).all()
        let holdings = try await MarketHoldings.valueByUser(guild: guild, on: ctx.db)
        let entries = wallets.map {
            LeaderboardEntry(userID: $0.userID, balance: $0.balance, holdings: holdings[$0.userID] ?? 0, deposited: $0.deposited)
        }
        try await ctx.reply(LeaderboardView.render(Leaderboard.rank(entries, by: metric), metric: metric), ephemeral: false)
    }
}
