// FastMode: menu bar toggle for AWDL.
// Left-click switches between Fast mode (AWDL off, smooth WiFi) and AirDrop mode (AWDL allowed).
// Right-click shows status and options. The root helper (awdl-guard.sh) does the actual switching.

import AppKit

let stateURL = URL(fileURLWithPath: "/Library/Application Support/FastMode/mode")
let autoReturnMinutes = 15

func awdlIsUp() -> Bool {
    var addrs: UnsafeMutablePointer<ifaddrs>?
    guard getifaddrs(&addrs) == 0, let first = addrs else { return false }
    defer { freeifaddrs(addrs) }
    var p: UnsafeMutablePointer<ifaddrs>? = first
    while let ifa = p {
        if String(cString: ifa.pointee.ifa_name) == "awdl0" {
            return (Int32(ifa.pointee.ifa_flags) & IFF_UP) != 0
        }
        p = ifa.pointee.ifa_next
    }
    return false
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    var returnAt: Date?
    var autoReturn: Bool {
        get { UserDefaults.standard.object(forKey: "autoReturn") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "autoReturn") }
    }

    var mode: String {
        (try? String(contentsOf: stateURL, encoding: .utf8))?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? "fast"
    }

    func setMode(_ m: String) {
        do {
            try m.write(to: stateURL, atomically: false, encoding: .utf8)
        } catch {
            let a = NSAlert()
            a.messageText = "FastMode couldn't switch modes"
            a.informativeText = "The helper doesn't seem to be installed. Run the installer again.\n\n\(error.localizedDescription)"
            a.runModal()
        }
        returnAt = (m == "airdrop" && autoReturn) ? Date().addingTimeInterval(Double(autoReturnMinutes * 60)) : nil
        refresh()
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        item.button?.target = self
        item.button?.action = #selector(clicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        if mode != "fast" { setMode("fast") }
        Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.tick() }
        refresh()
    }

    func tick() {
        if let r = returnAt, Date() >= r { setMode("fast") } else { refresh() }
    }

    func refresh() {
        let fast = mode == "fast"
        let up = awdlIsUp()
        let symbol: String
        let tip: String
        if fast && up {
            symbol = "exclamationmark.triangle"
            tip = "Fast mode is on, but AirDrop radio is still active. Helper may not be running."
        } else if fast {
            symbol = "bolt.fill"
            tip = "Fast mode: WiFi is smooth, AirDrop is off.\nClick to allow AirDrop."
        } else {
            symbol = "dot.radiowaves.left.and.right"
            tip = "AirDrop mode: AirDrop works, WiFi may spike.\nClick to go back to Fast mode."
        }
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: tip)
        item.button?.toolTip = tip
    }

    @objc func clicked() {
        let e = NSApp.currentEvent
        if e?.type == .rightMouseUp || e?.modifierFlags.contains(.control) == true {
            showMenu()
        } else {
            setMode(mode == "fast" ? "airdrop" : "fast")
        }
    }

    func showMenu() {
        let m = NSMenu()
        let fast = mode == "fast"
        var status = fast ? "⚡ Fast mode (AirDrop off)" : "AirDrop mode (AirDrop on)"
        if let r = returnAt {
            status += " — back to Fast in \(max(1, Int(ceil(r.timeIntervalSinceNow / 60)))) min"
        }
        m.addItem(withTitle: status, action: nil, keyEquivalent: "")
        m.addItem(.separator())
        let toggle = m.addItem(withTitle: fast ? "Allow AirDrop" : "Switch to Fast mode", action: #selector(toggleFromMenu), keyEquivalent: "")
        toggle.target = self
        let ar = m.addItem(withTitle: "Auto-return to Fast after \(autoReturnMinutes) min", action: #selector(toggleAutoReturn), keyEquivalent: "")
        ar.target = self
        ar.state = autoReturn ? .on : .off
        m.addItem(.separator())
        let q = m.addItem(withTitle: "Quit FastMode", action: #selector(quit), keyEquivalent: "")
        q.target = self
        item.menu = m
        item.button?.performClick(nil)
        item.menu = nil
    }

    @objc func toggleFromMenu() { setMode(mode == "fast" ? "airdrop" : "fast") }

    @objc func toggleAutoReturn() {
        autoReturn.toggle()
        if !autoReturn { returnAt = nil }
        else if mode == "airdrop" { returnAt = Date().addingTimeInterval(Double(autoReturnMinutes * 60)) }
    }

    // Quitting hands AWDL back to macOS so AirDrop isn't left broken with no icon to fix it.
    @objc func quit() {
        try? "airdrop".write(to: stateURL, atomically: false, encoding: .utf8)
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
