import Foundation

struct PollVoteSample: Sendable, Equatable {
    var at: Date
    var userId: String
    var choices: [Int]
    var other: Bool
}

struct PollShareHistory: Sendable, Equatable {
    var times: [Date]
    var shares: [[Double]]

    static func build(_ samples: [PollVoteSample], choiceCount: Int, includeOther: Bool, start: Date, end: Date, buckets: Int = 60) -> PollShareHistory {
        let series = choiceCount + (includeOther ? 1 : 0)
        let ordered = samples.sorted { $0.at < $1.at }
        let times = ChartBuckets.edges(start: start, end: max(end, start.addingTimeInterval(60)), count: buckets)
        var latest: [String: PollVoteSample] = [:]
        var cursor = 0
        var shares = Array(repeating: [Double](), count: series)
        for time in times {
            while cursor < ordered.count, ordered[cursor].at <= time {
                latest[ordered[cursor].userId] = ordered[cursor]
                cursor += 1
            }
            var counts = Array(repeating: 0, count: series)
            for vote in latest.values {
                for index in Set(vote.choices) where index >= 0 && index < choiceCount { counts[index] += 1 }
                if includeOther, vote.other { counts[choiceCount] += 1 }
            }
            for index in 0..<series {
                shares[index].append(latest.isEmpty ? 0 : Double(counts[index]) / Double(latest.count))
            }
        }
        return PollShareHistory(times: times, shares: shares)
    }

    var firstVote: Int? {
        times.indices.first { index in shares.contains { $0[index] > 0 } }
    }

    func samples(_ series: Int) -> [ChartSample] {
        guard let first = firstVote, shares.indices.contains(series) else { return [] }
        return (max(0, first - 1)..<times.count).map { ChartSample(date: times[$0], value: shares[series][$0]) }
    }
}
