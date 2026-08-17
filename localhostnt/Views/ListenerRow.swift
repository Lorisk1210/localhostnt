import SwiftUI

struct ListenerRow: View {
    let listener: ListeningPort
    let isTerminating: Bool
    let onTerminate: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(":\(listener.port)")
                .font(.system(.body, design: .monospaced, weight: .semibold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(Color.primary.opacity(0.065), in: RoundedRectangle(cornerRadius: 8))
                .frame(minWidth: 72, alignment: .leading)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(listener.processName)
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)

                    Text("PID \(listener.pid)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)

                    if listener.isCommonDeveloperPort {
                        Text("DEV")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.orange)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(.orange.opacity(0.1), in: Capsule())
                    }
                }

                Text(listener.commandSummary)
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .help(listener.commandSummary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if isTerminating {
                ProgressView()
                    .controlSize(.small)
                    .frame(width: 54)
            } else {
                Button(action: onTerminate) {
                    Label("Stop", systemImage: "stop.fill")
                        .font(.system(size: 11, weight: .semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .tint(.red)
                .help("Stop \(listener.processName) (PID \(listener.pid))")
                .accessibilityLabel("Stop \(listener.processName) on port \(listener.port)")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.primary.opacity(0.032), in: RoundedRectangle(cornerRadius: 11))
    }
}
