import XCTest
@testable import localhostnt

final class PortDiscoveryTests: XCTestCase {
    func testListeningPortRecognizesCommonDeveloperPorts() {
        let listener = ListeningPort(
            pid: 42,
            port: 5173,
            processName: "node",
            command: "node vite",
            address: "127.0.0.1"
        )

        XCTAssertTrue(listener.isCommonDeveloperPort)
        XCTAssertEqual(listener.hostDescription, "Localhost only")
    }

    func testWildcardListenerDescription() {
        let listener = ListeningPort(
            pid: 42,
            port: 8080,
            processName: "java",
            command: "",
            address: "*"
        )

        XCTAssertEqual(listener.hostDescription, "All interfaces")
        XCTAssertEqual(listener.commandSummary, "All interfaces")
    }

    func testLiveScanReturnsValidSortedPorts() throws {
        let listeners = try PortDiscovery.scan()

        XCTAssertTrue(listeners.allSatisfy { (1...65_535).contains($0.port) })
        XCTAssertEqual(listeners.map(\.port), listeners.map(\.port).sorted())
    }
}
