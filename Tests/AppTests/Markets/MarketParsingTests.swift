@testable import App
import Foundation
import Testing

@Suite struct MarketParsingTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func relativeDates() {
        #expect(CloseDateParser.parse("90m", now: now) == now.addingTimeInterval(5400))
        #expect(CloseDateParser.parse("12h", now: now) == now.addingTimeInterval(43_200))
        #expect(CloseDateParser.parse("7d", now: now) == now.addingTimeInterval(604_800))
        #expect(CloseDateParser.parse("2 w", now: now) == now.addingTimeInterval(1_209_600))
    }

    @Test func absoluteDates() {
        #expect(CloseDateParser.parse("2027-01-15 18:30", now: now) == Date(timeIntervalSince1970: 1_800_037_800))
        #expect(CloseDateParser.parse("2027-01-15", now: now) == Date(timeIntervalSince1970: 1_800_057_540))
        #expect(CloseDateParser.parse("<t:1900000000:R>", now: now) == Date(timeIntervalSince1970: 1_900_000_000))
        #expect(CloseDateParser.parse("1900000000", now: now) == Date(timeIntervalSince1970: 1_900_000_000))
    }

    @Test func invalidDates() {
        #expect(CloseDateParser.parse("soon", now: now) == nil)
        #expect(CloseDateParser.parse("", now: now) == nil)
        #expect(CloseDateParser.parse("0d", now: now) == nil)
        #expect(throws: UserError.self) { try CloseDateParser.future("2020-01-01", now: now) }
    }

    @Test func outcomeList() throws {
        #expect(try OutcomeListParser.parse(" Yes, No ,, Maybe ", mode: .single) == ["Yes", "No", "Maybe"])
        #expect(throws: UserError.self) { try OutcomeListParser.parse("Yes", mode: .single) }
        #expect(try OutcomeListParser.parse("Rain", mode: .independent) == ["Rain"])
        #expect(throws: UserError.self) { try OutcomeListParser.parse("A, a", mode: .multi) }
        #expect(throws: UserError.self) { try OutcomeListParser.parse("B", mode: .single, existing: ["b", "c"]) }
        #expect(try OutcomeListParser.parse("D", mode: .single, existing: ["B", "C"]) == ["D"])
        let many = (1...21).map(String.init).joined(separator: ",")
        #expect(throws: UserError.self) { try OutcomeListParser.parse(many, mode: .multi) }
    }

    @Test func winners() throws {
        let labels = ["Red", "Green", "Blue"]
        #expect(try WinnerParser.parse("green", labels: labels) == [1])
        #expect(try WinnerParser.parse("Red, Blue", labels: labels) == [0, 2])
        #expect(try WinnerParser.parse("3", labels: labels) == [2])
        #expect(try WinnerParser.parse("none", labels: labels) == [])
        #expect(throws: UserError.self) { try WinnerParser.parse("Purple", labels: labels) }
    }

    @Test func winnerSuggestions() {
        let labels = ["Red", "Green", "Blue"]
        #expect(WinnerParser.suggestions("", labels: labels) == ["Red", "Green", "Blue"])
        #expect(WinnerParser.suggestions("Red, b", labels: labels) == ["Red, Blue"])
        #expect(WinnerParser.suggestions("Red, ", labels: labels) == ["Red, Green", "Red, Blue"])
    }

    @Test func forumTags() {
        #expect(ForumTagPlan.parse(" Sports, sports, Politics ,") == ["Sports", "Politics"])
        #expect(ForumTagPlan.parse(nil) == [])
        #expect(ForumTagPlan.parse("a,b,c,d,e,f").count == 5)
        let plan = ForumTagPlan(existing: [.init(id: "1", name: "Sports"), .init(id: "2", name: "Tech")], requested: ["tech", "News", "news"])
        #expect(plan.matched == ["2"])
        #expect(plan.missing == ["News"])
    }

    @Test func tradeModalChoices() {
        #expect(TradeModalView.choices(.single).map(\.label) == ["Buy", "Sell"])
        #expect(TradeModalView.choices(.independent).map(\.label) == ["Buy Yes", "Sell Yes", "Buy No", "Sell No"])
        #expect(TradeModalView.parse(choice: "sell-no")! == (TradeAction.sell, ShareSide.no))
        #expect(TradeModalView.parse(choice: "bogus") == nil)
    }
}
