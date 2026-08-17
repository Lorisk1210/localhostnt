import AppKit
import SwiftUI

struct LocalhostMenuView: View {
    @ObservedObject var scanner: PortScanner

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            Group {
                if scanner.isScanning && scanner.listeners.isEmpty {
                    loadingState
                } else if scanner.listeners.isEmpty {
                    emptyState
                } else {
                    listenerList
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if let errorMessage = scanner.errorMessage {
                errorBanner(errorMessage)
            }

            Divider()
            footer
        }
        .frame(width: 410, height: 500)
        .background(.ultraThinMaterial)
        .task {
            await scanner.monitor()
        }
    }

    private var header: some View {
        HStack(spacing: 11) {
            LocalhostntLogo(size: 38)

            VStack(alignment: .leading, spacing: 2) {
                Text("localhost'nt")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                Text(listenerCountText)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                Task { await scanner.refresh() }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 13, weight: .semibold))
                    .rotationEffect(scanner.isScanning ? .degrees(360) : .zero)
                    .animation(
                        scanner.isScanning
                            ? .linear(duration: 0.8).repeatForever(autoreverses: false)
                            : .default,
                        value: scanner.isScanning
                    )
            }
            .buttonStyle(.borderless)
            .frame(width: 28, height: 28)
            .background(Color.primary.opacity(0.06), in: Circle())
            .disabled(scanner.isScanning)
            .help("Refresh listeners")
        }
        .padding(14)
    }

    private var listenerList: some View {
        ScrollView {
            LazyVStack(spacing: 7) {
                ForEach(scanner.listeners) { listener in
                    ListenerRow(
                        listener: listener,
                        isTerminating: scanner.terminatingPIDs.contains(listener.pid),
                        onTerminate: { scanner.terminate(listener) }
                    )
                }
            }
            .padding(10)
        }
        .scrollIndicators(.automatic)
    }

    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
                .controlSize(.regular)
            Text("Looking for listeners…")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(.green.opacity(0.1))
                Image(systemName: "checkmark")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.green)
            }
            .frame(width: 52, height: 52)

            Text("No listening ports")
                .font(.system(size: 14, weight: .semibold))
            Text("Nothing is holding a local TCP port right now.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .padding(30)
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.system(size: 10.5))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                scanner.errorMessage = nil
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(.orange.opacity(0.08))
    }

    private var footer: some View {
        HStack {
            Image(systemName: "circle.fill")
                .font(.system(size: 5))
                .foregroundStyle(scanner.errorMessage == nil ? .green : .orange)
            Text(lastCheckedText)
                .font(.system(size: 10.5))
                .foregroundStyle(.secondary)

            Spacer()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.plain)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(.secondary)
            .keyboardShortcut("q")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }

    private var listenerCountText: String {
        let count = scanner.listeners.count
        return count == 1 ? "1 active listener" : "\(count) active listeners"
    }

    private var lastCheckedText: String {
        guard let date = scanner.lastScannedAt else { return "Ready to scan" }
        return "Checked \(date.formatted(date: .omitted, time: .shortened))"
    }
}
