import AsyncHTTPClient
import Foundation
import NIOCore
import NIOFoundationCompat
import NIOHTTP1

struct PreviewHTTP: Sendable {
    static let discord = "Mozilla/5.0 (compatible; Discordbot/2.0; +https://discordapp.com)"
    static let facebook = "facebookexternalhit/1.1 (+http://www.facebook.com/externalhit_uatext.php)"
    static let twitter = "Twitterbot/1.0"
    static let browser = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
    static let mobile = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1"
    static let crawlers = [discord, facebook, twitter, browser]
    static let limit = 6 * 1024 * 1024

    let client: HTTPClient

    func data(_ url: String, agent: String = Self.browser, accept: String = "*/*", timeout: Int64 = 8) async -> Data? {
        var request = HTTPClientRequest(url: url)
        request.headers.add(name: "User-Agent", value: agent)
        request.headers.add(name: "Accept", value: accept)
        request.headers.add(name: "Accept-Language", value: "en-US,en;q=0.9")
        do {
            let response = try await client.execute(request, timeout: .seconds(timeout))
            guard (200..<300).contains(response.status.code) else { return nil }
            let buffer = try await response.body.collect(upTo: Self.limit)
            return Data(buffer: buffer)
        } catch {
            return nil
        }
    }

    func json<T: Decodable>(_ type: T.Type, _ url: String, agent: String = Self.browser) async -> T? {
        guard let data = await data(url, agent: agent, accept: "application/json") else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    func html(_ url: String, agent: String) async -> String? {
        guard let data = await data(url, agent: agent, accept: "text/html,application/xhtml+xml") else { return nil }
        return String(decoding: data, as: UTF8.self)
    }
}
