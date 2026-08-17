import Darwin
import Foundation

@MainActor
final class PortScanner: ObservableObject {
    @Published private(set) var listeners: [ListeningPort] = []
    @Published private(set) var isScanning = false
    @Published private(set) var terminatingPIDs = Set<Int32>()
    @Published private(set) var lastScannedAt: Date?
    @Published var errorMessage: String?

    private var scanTask: Task<Void, Never>?
    private var terminationTasks: [Int32: Task<Void, Never>] = [:]

    func monitor() async {
        while !Task.isCancelled {
            await refresh()
            try? await Task.sleep(for: .seconds(10))
        }
    }

    func refresh() async {
        scanTask?.cancel()
        isScanning = true
        errorMessage = nil

        let task = Task { () -> Result<[ListeningPort], Error> in
            await Task.detached(priority: .utility) {
                Result { try PortDiscovery.scan() }
            }.value
        }
        scanTask = Task {
            let result = await task.value
            guard !Task.isCancelled else { return }

            switch result {
            case .success(let listeners):
                self.listeners = listeners.filter { !self.terminatingPIDs.contains($0.pid) }
                self.lastScannedAt = Date()
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
            self.isScanning = false
        }
        await scanTask?.value
    }

    func terminate(_ listener: ListeningPort) {
        let pid = listener.pid
        guard pid > 1, pid != ProcessInfo.processInfo.processIdentifier else {
            errorMessage = "localhost'nt will not terminate this protected process."
            return
        }
        guard terminationTasks[pid] == nil else { return }

        terminatingPIDs.insert(pid)
        listeners.removeAll { $0.pid == pid }
        errorMessage = nil

        let task = Task { [weak self] in
            let termResult = Darwin.kill(pid, SIGTERM)
            if termResult != 0 {
                let code = errno
                await self?.finishTermination(
                    pid: pid,
                    error: Self.messageForKillError(code, processName: listener.processName)
                )
                return
            }

            try? await Task.sleep(for: .milliseconds(900))
            guard !Task.isCancelled else { return }

            if Darwin.kill(pid, 0) == 0 {
                let killResult = Darwin.kill(pid, SIGKILL)
                if killResult != 0 {
                    let code = errno
                    await self?.finishTermination(
                        pid: pid,
                        error: Self.messageForKillError(code, processName: listener.processName)
                    )
                    return
                }
                try? await Task.sleep(for: .milliseconds(250))
            }

            await self?.finishTermination(pid: pid, error: nil)
        }
        terminationTasks[pid] = task
    }

    private func finishTermination(pid: Int32, error: String?) async {
        terminatingPIDs.remove(pid)
        terminationTasks[pid] = nil
        if let error { errorMessage = error }
        await refresh()
    }

    nonisolated private static func messageForKillError(
        _ code: Int32,
        processName: String
    ) -> String {
        switch code {
        case EPERM:
            return "macOS denied permission to stop \(processName). It may belong to another user."
        case ESRCH:
            return "\(processName) already stopped."
        default:
            return "Could not stop \(processName): \(String(cString: strerror(code)))."
        }
    }
}
