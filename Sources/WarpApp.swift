import SwiftUI
import Cocoa
import ApplicationServices

@main
struct WarpApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var eventMonitor: Any?
    private var lastOptionPress: TimeInterval = 0
    private let doubleTapThreshold: TimeInterval = 0.3

    func applicationDidFinishLaunching(_ notification: Notification) {
        checkAccessibilityPermissions()
        setupMenuBar()
        setupGlobalShortcut()
    }

    private func checkAccessibilityPermissions() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        AXIsProcessTrustedWithOptions(options as CFDictionary)
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "cursorarrow.motionlines", accessibilityDescription: "Warp")
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Warp Cursor (⌥ + ⌥)", action: #selector(triggerWarp), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit Warp", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem.menu = menu
    }

    private func setupGlobalShortcut() {
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleFlagsChanged(event)
        }
    }

    private func handleFlagsChanged(_ event: NSEvent) {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if flags == .option {
            let now = ProcessInfo.processInfo.systemUptime
            if now - lastOptionPress < doubleTapThreshold {
                triggerWarp()
                lastOptionPress = 0
            } else {
                lastOptionPress = now
            }
        }
    }

    @objc private func triggerWarp() {
        let screens = NSScreen.screens
        guard screens.count > 1 else { return }

        let currentMouse = NSEvent.mouseLocation
        guard let currentScreen = screens.first(where: { NSMouseInRect(currentMouse, $0.frame, false) }),
              let currentIndex = screens.firstIndex(of: currentScreen) else { return }

        let nextIndex = (currentIndex + 1) % screens.count
        let targetScreen = screens[nextIndex]

        let targetPoint = findTargetWindowCenter(on: targetScreen) ?? CGPoint(x: targetScreen.frame.midX, y: targetScreen.frame.midY)
        
        let primaryHeight = screens[0].frame.height
        let cgPoint = CGPoint(x: targetPoint.x, y: primaryHeight - targetPoint.y)

        CGWarpMouseCursorPosition(cgPoint)
        CGAssociateMouseAndMouseCursorPosition(1)
    }

    private func findTargetWindowCenter(on screen: NSScreen) -> CGPoint? {
        guard let windowList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return nil
        }

        let primaryHeight = NSScreen.screens[0].frame.height

        for window in windowList {
            guard let layer = window[kCGWindowLayer as String] as? Int, layer == 0,
                  let boundsDict = window[kCGWindowBounds as String] as? [String: CGFloat],
                  let x = boundsDict["X"], let y = boundsDict["Y"],
                  let w = boundsDict["Width"], let h = boundsDict["Height"],
                  w > 100 && h > 100 else { continue }

            let cocoaY = primaryHeight - y - h
            let windowRect = CGRect(x: x, y: cocoaY, width: w, height: h)

            if screen.frame.intersects(windowRect) {
                return CGPoint(x: windowRect.midX, y: windowRect.midY)
            }
        }
        return nil
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
