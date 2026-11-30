import DiscordBM

enum PortfolioCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        let user = data.string("user") ?? ctx.userId.rawValue
        let wallet = try await MarketWallets.peek(guild: guild, user: user, on: ctx.db)
        let holdings = try await MarketHoldings.open(guild: guild, user: user, on: ctx.db)
        try await ctx.reply(PortfolioView.render(user: user, balance: wallet.balance, holdings: holdings))
    }
}
