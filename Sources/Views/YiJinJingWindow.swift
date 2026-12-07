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
            window.makeFirstResponder(nil)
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
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "gofree · 易筋经十二式"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.backgroundColor = NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? Theme.rgb(24, 23, 21)
                : Theme.rgb(246, 243, 236)
        }
        window.contentView = hosting
        window.isReleasedWhenClosed = false
        window.level = .floating
        window.center()
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(nil)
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
