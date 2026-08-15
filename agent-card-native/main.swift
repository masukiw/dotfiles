import AppKit
import SwiftUI

private let imagePath = NSString(string: "~/Pictures/102233016_p0.png").expandingTildeInPath

@main
private final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: NSPanel?
    private var escapeMonitor: Any?

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let card = CardView(onClose: { [weak self] in self?.closeCard() })
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 656, height: 332),
            styleMask: [.titled, .fullSizeContentView, .resizable, .closable],
            backing: .buffered,
            defer: false
        )

        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.standardWindowButton(.closeButton)?.isHidden = true
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.standardWindowButton(.zoomButton)?.isHidden = true
        panel.isFloatingPanel = true
        panel.isMovableByWindowBackground = true
        panel.minSize = NSSize(width: 540, height: 280)
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.contentViewController = NSHostingController(rootView: card)
        panel.center()
        self.panel = panel

        // Launch Services assigns a Space during startup. Ordering the panel on
        // the next run-loop turn attaches it to the Space that is actually visible.
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            panel.makeKeyAndOrderFront(nil)
            panel.orderFrontRegardless()
        }

        escapeMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 {
                self?.closeCard()
                return nil
            }
            return event
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    private func closeCard() {
        if let escapeMonitor {
            NSEvent.removeMonitor(escapeMonitor)
        }
        panel?.close()
        NSApp.terminate(nil)
    }
}

private struct CardView: View {
    let onClose: () -> Void
    private let info = SystemInfo.current

    var body: some View {
        HStack(spacing: 18) {
            ArtworkView()

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(info.user + "@" + info.host)
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundStyle(Color(red: 0.43, green: 0.80, blue: 0.76))
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .semibold))
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(Color(red: 0.65, green: 0.72, blue: 0.84))
                    .background(Color.white.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }

                Rectangle()
                    .fill(Color(red: 0.86, green: 0.89, blue: 0.96).opacity(0.72))
                    .frame(width: 208, height: 1)

                Text("Profile")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(Color(red: 0.86, green: 0.89, blue: 0.96))

                InfoRows(rows: info.profileRows)

                Text("Hardware")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(Color(red: 0.86, green: 0.89, blue: 0.96))

                InfoRows(rows: info.hardwareRows)

                ColorSwatches(colors: info.swatches)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.141, green: 0.153, blue: 0.227).opacity(0.76))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(red: 0.38, green: 0.72, blue: 0.73).opacity(0.62), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .frame(minWidth: 540, minHeight: 280)
    }
}

private struct ArtworkView: View {
    var body: some View {
        Group {
            if let image = NSImage(contentsOfFile: imagePath) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color(red: 0.12, green: 0.16, blue: 0.18)
            }
        }
        .frame(width: 170)
        .frame(maxHeight: .infinity)
        .clipped()
        .overlay(
            RoundedRectangle(cornerRadius: 7)
                .stroke(Color(red: 0.50, green: 0.72, blue: 0.76).opacity(0.45), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }
}

private struct InfoRows: View {
    let rows: [(String, String)]

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(row.0)
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(Color(red: 0.43, green: 0.80, blue: 0.76))
                        .frame(width: 62, alignment: .leading)
                    Text(row.1)
                        .font(.system(size: 11, weight: .regular, design: .monospaced))
                        .foregroundStyle(Color(red: 0.86, green: 0.89, blue: 0.96))
                        .monospacedDigit()
                        .lineLimit(1)
                }
            }
        }
    }
}

private struct ColorSwatches: View {
    let colors: [Color]

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            SwatchRow(colors: Array(colors.prefix(8)))
            SwatchRow(colors: Array(colors.dropFirst(8)))
        }
    }
}

private struct SwatchRow: View {
    let colors: [Color]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(colors.indices, id: \.self) { index in
                Rectangle()
                    .fill(colors[index])
                    .frame(width: 16, height: 8)
            }
        }
    }
}

private struct SystemInfo {
    let user: String
    let host: String
    let profileRows: [(String, String)]
    let hardwareRows: [(String, String)]
    let swatches: [Color]

    static let current: SystemInfo = {
        let process = ProcessInfo.processInfo
        let version = process.operatingSystemVersion
        let memory = UInt64(sysctlValue("hw.memsize") ?? "0") ?? 0
        let cores = sysctlValue("hw.ncpu") ?? "?"
        let chip = systemProfilerValue("Chip") ?? "Apple Silicon"
        let model = systemProfilerValue("Model Name") ?? sysctlValue("hw.model") ?? "Mac"
        let bootSeconds = bootTimeSeconds()
        let uptime = bootSeconds.map { formatUptime(Date().timeIntervalSince1970 - $0) } ?? "Unknown"

        return SystemInfo(
            user: NSUserName(),
            host: Host.current().localizedName ?? "Mac",
            profileRows: [
                ("OS", "macOS \(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"),
                ("Host", model),
                ("Uptime", uptime),
                ("Shell", ProcessInfo.processInfo.environment["SHELL"] ?? "/bin/zsh"),
                ("Terminal", ProcessInfo.processInfo.environment["TERM_PROGRAM"] ?? "Agent Card")
            ],
            hardwareRows: [
                ("CPU", "\(chip) (\(cores) cores)"),
                ("GPU", chip + " integrated"),
                ("Memory", formatBytes(memory) + " unified")
            ],
            swatches: [
                Color(red: 0.31, green: 0.33, blue: 0.42),
                Color(red: 0.93, green: 0.49, blue: 0.55),
                Color(red: 0.65, green: 0.78, blue: 0.39),
                Color(red: 0.96, green: 0.75, blue: 0.37),
                Color(red: 0.54, green: 0.66, blue: 0.95),
                Color(red: 0.78, green: 0.59, blue: 0.94),
                Color(red: 0.56, green: 0.78, blue: 0.81),
                Color(red: 0.71, green: 0.73, blue: 0.82),
                Color(red: 0.38, green: 0.40, blue: 0.50),
                Color(red: 0.94, green: 0.55, blue: 0.60),
                Color(red: 0.72, green: 0.84, blue: 0.47),
                Color(red: 0.98, green: 0.80, blue: 0.49),
                Color(red: 0.62, green: 0.73, blue: 0.99),
                Color(red: 0.85, green: 0.69, blue: 0.99),
                Color(red: 0.65, green: 0.87, blue: 0.89),
                Color(red: 0.80, green: 0.82, blue: 0.91)
            ]
        )
    }()
}

private func sysctlValue(_ name: String) -> String? {
    let task = Process()
    task.executableURL = URL(fileURLWithPath: "/usr/sbin/sysctl")
    task.arguments = ["-n", name]
    let output = Pipe()
    task.standardOutput = output
    try? task.run()
    task.waitUntilExit()
    guard task.terminationStatus == 0 else { return nil }
    return String(data: output.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)?
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

private func systemProfilerValue(_ label: String) -> String? {
    let task = Process()
    task.executableURL = URL(fileURLWithPath: "/usr/sbin/system_profiler")
    task.arguments = ["SPHardwareDataType"]
    let output = Pipe()
    task.standardOutput = output
    try? task.run()
    task.waitUntilExit()
    guard let text = String(data: output.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) else { return nil }
    return text.split(separator: "\n").first { $0.trimmingCharacters(in: .whitespaces).hasPrefix(label + ":") }?
        .split(separator: ":", maxSplits: 1).last?
        .trimmingCharacters(in: .whitespaces)
}

private func bootTimeSeconds() -> TimeInterval? {
    guard let output = sysctlValue("kern.boottime"),
          let match = output.range(of: "sec = "),
          let seconds = Double(output[match.upperBound...].split(separator: ",").first ?? "") else {
        return nil
    }
    return seconds
}

private func formatUptime(_ interval: TimeInterval) -> String {
    let totalMinutes = max(0, Int(interval) / 60)
    let days = totalMinutes / 1_440
    let hours = (totalMinutes % 1_440) / 60
    let minutes = totalMinutes % 60
    return "\(days)d \(hours)h \(minutes)m"
}

private func formatBytes(_ bytes: UInt64) -> String {
    let gib = Double(bytes) / 1_073_741_824
    return String(format: "%.0f GB", gib)
}
