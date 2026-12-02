import AppKit
import SwiftUI

/// 「易筋经十二式」独立引导窗口
@MainActor
enum YiJinJingWindow {

    private static var window: NSWindow?

    static func isYiJinJingWindow(_ candidate: NSWindow) -> Bool {
        window === candidate
    }

    static func open() {
        NSApp.activate(ignoringOtherApps: true)
        dismissMenuBarWindow()
        if let window {
            window.makeKeyAndOrderFront(nil)
            return
        }

        let size = NSSize(
            width: YiJinJingView.defaultWidth,
            height: YiJinJingView.defaultHeight
        )
        let root = YiJinJingView(manager: YiJinJingManager.shared)
        let hosting = NSHostingView(rootView: root)
        hosting.sizingOptions = []
        hosting.frame = NSRect(origin: .zero, size: size)

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "gofree · 易筋经十二式"
        window.contentView = hosting
        window.isReleasedWhenClosed = false
        window.level = .floating
        window.center()
        window.makeKeyAndOrderFront(nil)
        self.window = window
    }

    private static func dismissMenuBarWindow() {
        for candidate in NSApp.windows where candidate.isVisible {
            if candidate === window { continue }
            if SettingsWindow.isSettingsWindow(candidate) { continue }
            if ExpandedWindow.isExpandedWindow(candidate) { continue }
            if DivinationWindow.isDivinationWindow(candidate) { continue }
            if RestWindow.isRestWindow(candidate) { continue }
            if RestPopupWindow.isPopupWindow(candidate) { continue }
            if MusicWindow.isMusicWindow(candidate) { continue }
            if LunchNapWindow.isLunchNapWindow(candidate) { continue }
            candidate.orderOut(nil)
        }
    }
}
