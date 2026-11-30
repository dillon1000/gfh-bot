import Fluent
import Foundation

enum MarketWallets {
    static func find(guild: String, user: String, on db: any Database) async throws -> MarketWallet? {
        try await MarketWallet.query(on: db).filter(\.$guildID == guild).filter(\.$userID == user).first()
    }

    static func fetchOrCreate(guild: String, user: String, on db: any Database) async throws -> MarketWallet {
        if let wallet = try await find(guild: guild, user: user, on: db) { return wallet }
        let start = try await MarketConfig.forGuild(guild, on: db)?.startingBalance ?? MarketConfig.defaultStartingBalance
        let wallet = MarketWallet(guildID: guild, userID: user, balance: start)
        try await wallet.create(on: db)
        try await MarketLedgerEntry(wallet: wallet, kind: .start, amount: start).create(on: db)
        return wallet
    }

    static func peek(guild: String, user: String, on db: any Database) async throws -> (balance: Double, deposited: Double) {
        if let wallet = try await find(guild: guild, user: user, on: db) { return (wallet.balance, wallet.deposited) }
        let start = try await MarketConfig.forGuild(guild, on: db)?.startingBalance ?? MarketConfig.defaultStartingBalance
        return (start, start)
    }
}
