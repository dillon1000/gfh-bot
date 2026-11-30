import Foundation

struct ChartRenderError: Error, CustomStringConvertible {
    let description: String
}

enum ChartRasterizer {
    static let timeout: TimeInterval = 10
    private static let ignoreBrokenPipe: Void = { signal(SIGPIPE, SIG_IGN) }()

    static var executable: URL? {
        let paths = (ProcessInfo.processInfo.environment["PATH"] ?? "/usr/bin:/usr/local/bin").split(separator: ":")
        return paths.map { URL(fileURLWithPath: String($0)).appendingPathComponent("rsvg-convert") }
            .first { FileManager.default.isExecutableFile(atPath: $0.path) }
    }

    static func png(_ svg: String) async throws -> Data {
        guard let url = executable else { throw ChartRenderError(description: "rsvg-convert not installed") }
        _ = ignoreBrokenPipe
        let input = Data(svg.utf8)
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .utility).async {
                continuation.resume(with: Result { try run(url, input) })
            }
        }
    }

    private static func run(_ url: URL, _ input: Data) throws -> Data {
        let process = Process()
        process.executableURL = url
        process.arguments = ["--format", "png"]
        let stdin = Pipe(), stdout = Pipe()
        process.standardInput = stdin
        process.standardOutput = stdout
        process.standardError = FileHandle.nullDevice
        try process.run()
        let writer = stdin.fileHandleForWriting
        DispatchQueue.global(qos: .utility).async {
            try? writer.write(contentsOf: input)
            try? writer.close()
        }
        let watchdog = DispatchWorkItem { [process] in
            if process.isRunning { process.terminate() }
        }
        DispatchQueue.global().asyncAfter(deadline: .now() + timeout, execute: watchdog)
        let output = stdout.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        watchdog.cancel()
        guard process.terminationReason == .exit, process.terminationStatus == 0, !output.isEmpty else {
            throw ChartRenderError(description: "rsvg-convert failed (\(process.terminationStatus))")
        }
        return output
    }
}
