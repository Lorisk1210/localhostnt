import Foundation

enum PortDiscoveryError: LocalizedError {
    case lsofFailed(String)

    var errorDescription: String? {
        switch self {
        case .lsofFailed(let detail):
            return detail.isEmpty
                ? "Could not inspect listening ports."
                : "Could not inspect listening ports: \(detail)"
        }
    }
}

enum PortDiscovery {
    private struct ProcessRecord {
        var pid: Int32
        var name: String = "Unknown process"
        var endpoints: [(address: String, port: Int)] = []
    }

    static func scan() throws -> [ListeningPort] {
        let output = try ProcessRunner.run(
            "/usr/sbin/lsof",
            arguments: ["-nP", "-iTCP", "-sTCP:LISTEN", "-Fpcn"]
        )

        // lsof returns 1 when it finds no matching files, which is a valid empty state.
        guard output.exitCode == 0 || output.exitCode == 1 else {
            let detail = String(decoding: output.standardError, as: UTF8.self)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            throw PortDiscoveryError.lsofFailed(detail)
        }

        let text = String(decoding: output.standardOutput, as: UTF8.self)
        var records: [ProcessRecord] = []
        var currentRecord: ProcessRecord?

        for line in text.split(whereSeparator: \.isNewline) {
            guard let field = line.first else { continue }
            let value = String(line.dropFirst())

            switch field {
            case "p":
                if let currentRecord { records.append(currentRecord) }
                guard let pid = Int32(value) else {
                    currentRecord = nil
                    continue
                }
                currentRecord = ProcessRecord(pid: pid)
            case "c":
                currentRecord?.name = value
            case "n":
                if let endpoint = parseEndpoint(value) {
                    currentRecord?.endpoints.append(endpoint)
                }
            default:
                continue
            }
        }

        if let currentRecord { records.append(currentRecord) }

        var commandCache: [Int32: String] = [:]
        var seen = Set<String>()
        var listeners: [ListeningPort] = []

        for record in records {
            let command = commandCache[record.pid] ?? commandLine(for: record.pid)
            commandCache[record.pid] = command

            for endpoint in record.endpoints {
                let key = "\(record.pid):\(endpoint.port):\(endpoint.address)"
                guard seen.insert(key).inserted else { continue }

                listeners.append(
                    ListeningPort(
                        pid: record.pid,
                        port: endpoint.port,
                        processName: record.name,
                        command: command,
                        address: endpoint.address
                    )
                )
            }
        }

        return listeners.sorted {
            if $0.port != $1.port { return $0.port < $1.port }
            if $0.processName != $1.processName { return $0.processName < $1.processName }
            return $0.pid < $1.pid
        }
    }

    private static func parseEndpoint(_ endpoint: String) -> (address: String, port: Int)? {
        guard let separator = endpoint.lastIndex(of: ":") else { return nil }
        let rawAddress = String(endpoint[..<separator])
        let rawPort = endpoint[endpoint.index(after: separator)...]
        guard let port = Int(rawPort), (1...65_535).contains(port) else { return nil }

        let address: String
        if rawAddress.hasPrefix("[") && rawAddress.hasSuffix("]") {
            address = String(rawAddress.dropFirst().dropLast())
        } else {
            address = rawAddress
        }
        return (address.isEmpty ? "*" : address, port)
    }

    private static func commandLine(for pid: Int32) -> String {
        guard let result = try? ProcessRunner.run(
            "/bin/ps",
            arguments: ["-ww", "-p", String(pid), "-o", "command="]
        ), result.exitCode == 0 else {
            return ""
        }

        return String(decoding: result.standardOutput, as: UTF8.self)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
