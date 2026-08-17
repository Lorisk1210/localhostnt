import Foundation

struct ListeningPort: Identifiable, Hashable, Sendable {
    let pid: Int32
    let port: Int
    let processName: String
    let command: String
    let address: String

    var id: String { "\(pid):\(port):\(address)" }

    var hostDescription: String {
        switch address {
        case "127.0.0.1", "::1", "localhost":
            return "Localhost only"
        case "*", "0.0.0.0", "::":
            return "All interfaces"
        default:
            return address
        }
    }

    var isCommonDeveloperPort: Bool {
        Self.commonDeveloperPorts.contains(port)
            || (3000...3999).contains(port)
            || (5000...5999).contains(port)
            || (8000...8999).contains(port)
    }

    var commandSummary: String {
        guard !command.isEmpty else { return hostDescription }
        return command
    }

    private static let commonDeveloperPorts: Set<Int> = [
        3000, 3001, 4000, 4200, 4321, 5000, 5173, 5432, 6379, 7000,
        8000, 8001, 8080, 8081, 8443, 9000, 9090, 9229, 27017
    ]
}
