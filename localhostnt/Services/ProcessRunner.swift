import Foundation

struct ProcessOutput: Sendable {
    let standardOutput: Data
    let standardError: Data
    let exitCode: Int32
}

enum ProcessRunner {
    static func run(_ executable: String, arguments: [String]) throws -> ProcessOutput {
        let process = Process()
        let stdout = Pipe()
        let stderr = Pipe()

        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.standardOutput = stdout
        process.standardError = stderr

        try process.run()
        process.waitUntilExit()

        return ProcessOutput(
            standardOutput: stdout.fileHandleForReading.readDataToEndOfFile(),
            standardError: stderr.fileHandleForReading.readDataToEndOfFile(),
            exitCode: process.terminationStatus
        )
    }
}
