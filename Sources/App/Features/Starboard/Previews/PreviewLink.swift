import Foundation

enum PreviewLink: Equatable, Sendable {
    case x(id: String)
    case bluesky(handle: String, post: String)
    case threads(URL)
    case instagram(code: String)
    case web(URL)

    static let xHosts = [
        "x.com", "twitter.com", "vxtwitter.com", "fxtwitter.com", "fixvx.com", "fixupx.com", "twittpr.com",
        "xcancel.com", "nitter.net", "nitter.poast.org", "girlcockx.com", "stupidpenisx.com", "cunnyx.com", "xfixup.com",
    ]
    static let blueskyHosts = ["bsky.app", "fxbsky.app", "vxbsky.app", "bskyx.app", "bsyy.app", "bskye.app"]
    static let threadsHosts = ["threads.net", "threads.com", "fixthreads.net", "vxthreads.net", "fixthreads.com"]
    static let instagramHosts = [
        "instagram.com", "ddinstagram.com", "kkinstagram.com", "instagramez.com", "uuinstagram.com",
        "eeinstagram.com", "vxinstagram.com", "d.ddinstagram.com", "g.ddinstagram.com",
    ]
    static let skippedHosts = ["discord.com", "discordapp.com", "discord.gg", "cdn.discordapp.com", "media.discordapp.net", "tenor.com", "giphy.com"]

    static let mediaExtensions: Set<String> = ["png", "jpg", "jpeg", "gif", "webp", "mp4", "mov", "webm", "mp3", "pdf"]

    static func first(in text: String) -> (link: PreviewLink, raw: String)? {
        for raw in urls(in: text) {
            if let link = parse(raw) { return (link, raw) }
        }
        return nil
    }

    static func urls(in text: String) -> [String] {
        let pattern = #"https?://[^\s<>|]+"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let range = NSRange(text.startIndex..., in: text)
        return regex.matches(in: text, range: range).compactMap { match in
            Range(match.range, in: text).map { String(text[$0]).trimmingCharacters(in: CharacterSet(charactersIn: ").,!?'\"*_~>")) }
        }
    }

    static func parse(_ raw: String) -> PreviewLink? {
        guard let url = URL(string: raw), let host = url.host?.lowercased(), url.scheme?.hasPrefix("http") == true else { return nil }
        let parts = url.path.split(separator: "/").map(String.init)
        if matches(host, skippedHosts) || mediaExtensions.contains(url.pathExtension.lowercased()) { return nil }
        if matches(host, xHosts) {
            guard let index = parts.firstIndex(where: { $0 == "status" || $0 == "statuses" }), index + 1 < parts.count else { return .web(url) }
            let id = parts[index + 1].prefix { $0.isNumber }
            return id.isEmpty ? .web(url) : .x(id: String(id))
        }
        if matches(host, blueskyHosts), parts.count >= 4, parts[0] == "profile", parts[2] == "post" {
            return .bluesky(handle: parts[1], post: parts[3])
        }
        if matches(host, threadsHosts), parts.contains("post") || parts.contains("t") {
            var canonical = URLComponents()
            canonical.scheme = "https"
            canonical.host = "www.threads.com"
            canonical.path = url.path
            return canonical.url.map(PreviewLink.threads)
        }
        if matches(host, instagramHosts) {
            guard let index = parts.firstIndex(where: { ["p", "reel", "reels", "tv"].contains($0) }), index + 1 < parts.count else { return .web(url) }
            return .instagram(code: parts[index + 1])
        }
        return .web(url)
    }

    private static func matches(_ host: String, _ list: [String]) -> Bool {
        list.contains { host == $0 || host.hasSuffix("." + $0) }
    }
}
