import SwiftUI

@main
struct LocalhostntApp: App {
    @StateObject private var scanner = PortScanner()

    var body: some Scene {
        MenuBarExtra {
            LocalhostMenuView(scanner: scanner)
        } label: {
            Image(nsImage: LocalhostntIcon.menuBarImage)
                .accessibilityLabel("localhost'nt")
        }
        .menuBarExtraStyle(.window)
    }
}
