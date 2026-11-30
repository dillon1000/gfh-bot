import DiscordBM
import Fluent

enum GrantCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        let user = try data.requireString("user")
        guard let amount = data.double("amount"), amount > 0, amount <= TradeEngine.maxAmount else { throw UserError("Invalid amount.") }
        let note = data.string("note")
        let actor = ctx.userId.rawValue
        let db = ctx.db
        let balance = try await MarketLocks(redis: ctx.bot.redis).with([MarketLocks.wallet(guild: guild, user: user)]) {
            try await db.transaction { tx in
                let wallet = try await MarketWallets.fetchOrCreate(guild: guild, user: user, on: tx)
                wallet.balance += amount
                wallet.deposited += amount
                try await wallet.save(on: tx)
                try await MarketLedgerEntry(wallet: wallet, kind: .grant, amount: amount, actorID: actor).create(on: tx)
                return wallet.balance
            }
        }
        let server = try? await ctx.client.getGuild(id: GuildSnowflake(guild)).decode().name
        var text = "Received **\(MarketFormat.coins(amount))**\n-# \(server ?? "Server") · Balance \(MarketFormat.coins(balance))"
        if let note { text += "\n\(note)" }
        do {
            try await ctx.bot.dm(UserSnowflake(user), [UI.container([UI.text(text)], accent: UI.success)])
            try await ctx.reply("Granted.")
        } catch {
            try await ctx.reply("Granted. DM failed.")
        }
    }
}
