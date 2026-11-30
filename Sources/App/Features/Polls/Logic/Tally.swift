struct Ballot: Sendable, Equatable {
    var choices: [Int]
    var other: String?
    var text: String?
}

struct Tally: Sendable, Equatable {
    var counts: [Int]
    var other: Int
    var voters: Int

    init(choiceCount: Int, ballots: [Ballot]) {
        var counts = Array(repeating: 0, count: choiceCount)
        var other = 0
        for ballot in ballots {
            for index in Set(ballot.choices) where counts.indices.contains(index) { counts[index] += 1 }
            if ballot.other != nil { other += 1 }
        }
        self.counts = counts
        self.other = other
        voters = ballots.count
    }

    func share(_ index: Int) -> Double {
        guard voters > 0, counts.indices.contains(index) else { return 0 }
        return Double(counts[index]) / Double(voters) * 100
    }

    var otherShare: Double { voters > 0 ? Double(other) / Double(voters) * 100 : 0 }

    var leader: Int? {
        guard let top = counts.max(), top > 0 else { return nil }
        return counts.firstIndex(of: top)
    }
}

enum Outcome: String, Codable, Sendable {
    case passed, failedQuorum, failedThreshold

    var label: String {
        switch self {
        case .passed: "Passed"
        case .failedQuorum: "Failed · no quorum"
        case .failedThreshold: "Failed"
        }
    }
}

struct OutcomeRule: Sendable, Equatable {
    var quorum: Int?
    var threshold: Double?
    var thresholdChoice: Int?

    func evaluate(_ tally: Tally) -> Outcome? {
        if let quorum, tally.voters < quorum { return .failedQuorum }
        guard let threshold else { return quorum == nil ? nil : .passed }
        let share = (thresholdChoice ?? tally.leader).map(tally.share) ?? 0
        return share >= threshold ? .passed : .failedThreshold
    }
}
