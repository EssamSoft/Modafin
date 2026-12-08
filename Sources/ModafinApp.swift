// Modafin — Copyright (c) 2026 Essam (EssamSoft). MIT License.

import AppKit

@MainActor
final class ModafinApp: NSObject, NSApplicationDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let toggleItem = NSMenuItem(title: "", action: #selector(toggleSleep), keyEquivalent: "")
    private let quitItem = NSMenuItem(title: "خروج", action: #selector(restoreAndQuit), keyEquivalent: "q")
    private let settingsQueue = DispatchQueue(label: "Modafin.settings", qos: .utility)
    private var currentSetting: SleepSetting?
    private var isBusy = true

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        menu.autoenablesItems = false
        for item in [toggleItem, quitItem] {
            item.target = self
            menu.addItem(item)
        }
        statusItem.menu = menu

        updateMenu()
        renderIcon(title: "جارٍ قراءة إعداد السكون…", symbol: "hourglass", fallback: "…")

        settingsQueue.async { [weak self] in
            let setting = SleepSetting.read()
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.isBusy = false
                self.updateStatus(setting)
            }
        }
    }

    @objc private func toggleSleep() {
        changeSetting(to: currentSetting == .blocked ? .allowed : .blocked)
    }

    @objc private func restoreAndQuit() {
        changeSetting(to: .allowed, quitOnSuccess: true)
    }

    private func changeSetting(to requested: SleepSetting, quitOnSuccess: Bool = false) {
        guard !isBusy else { return }
        isBusy = true
        updateMenu()

        settingsQueue.async { [weak self] in
            let result = requested.apply()
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.isBusy = false

                switch result {
                case .applied:
                    self.updateStatus(requested)
                    if quitOnSuccess {
                        NSApp.terminate(nil)
                    }
                case .cancelled:
                    self.updateMenu()
                case .failed:
                    self.updateMenu()
                    self.showChangeError(quitOnSuccess: quitOnSuccess)
                }
            }
        }
    }

    private func updateMenu() {
        toggleItem.title = currentSetting == .blocked
            ? "اعادة الافتراضي - سماح بالنوم"
            : "تفعيل المنع من النوم"
        toggleItem.isEnabled = !isBusy
        quitItem.isEnabled = !isBusy
    }

    private func showChangeError(quitOnSuccess: Bool) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = quitOnSuccess ? "تعذّر إعادة السماح بالنوم" : "تعذّر تغيير إعداد السكون"
        alert.informativeText = quitOnSuccess
            ? "سيبقى التطبيق مفتوحًا. حاول الخروج مرة أخرى باستخدام صلاحية مدير."
            : "حاول مرة أخرى باستخدام صلاحية مدير."
        alert.addButton(withTitle: "حسنًا")
        if #available(macOS 14, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
        alert.runModal()
    }

    private func updateStatus(_ setting: SleepSetting?) {
        currentSetting = setting
        updateMenu()
        switch setting {
        case .allowed:
            renderIcon(title: "النوم مسموح", symbol: "moon.zzz.fill", fallback: "☾")
        case .blocked:
            renderIcon(title: "النوم ممنوع", symbol: "sun.max.fill", fallback: "☀")
        case nil:
            renderIcon(title: "تعذّرت قراءة إعداد السكون", symbol: "questionmark.circle", fallback: "?")
        }
    }

    private func renderIcon(title: String, symbol: String, fallback: String) {
        let button = statusItem.button
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)?
            .withSymbolConfiguration(.init(pointSize: 14, weight: .medium))
        image?.isTemplate = true
        button?.image = image
        button?.title = image == nil ? fallback : ""
        button?.toolTip = title
        button?.setAccessibilityLabel(title)
    }
}

@main
struct ModafinLauncher {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        let delegate = ModafinApp()
        app.delegate = delegate
        withExtendedLifetime(delegate) {
            app.run()
        }
    }
}
