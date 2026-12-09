import AppKit
import SwiftUI

/// 「午休 NSDR」独立窗口：20 分钟非睡眠深度休息 + 528Hz 引导音频 + 每日午休提醒
@MainActor
enum LunchNapWindow {

    private static var window: NSWindow?

    static func isLunchNapWindow(_ candidate: NSWindow) -> Bool {
        window === candidate
    }

    static func open() {
        NSApp.activate(ignoringOtherApps: true)
        dismissMenuBarWindow()
        LunchNapManager.shared.refreshTodayCountIfNeeded()
        if let window {
            window.makeKeyAndOrderFront(nil)
            return
        }

        let root = LunchNapView(manager: LunchNapManager.shared)
        let hosting = NSHostingView(rootView: root)
        hosting.sizingOptions = []
        hosting.frame = NSRect(x: 0, y: 0, width: LunchNapView.defaultWidth, height: 600)
        hosting.layoutSubtreeIfNeeded()
        let fitting = hosting.fittingSize
        let size = NSSize(
            width: LunchNapView.defaultWidth,
            height: max(LunchNapView.defaultHeight, fitting.height)
        )
        hosting.frame = NSRect(origin: .zero, size: size)

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "gofree · 午休 NSDR"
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
            if YiJinJingWindow.isYiJinJingWindow(candidate) { continue }
            candidate.orderOut(nil)
        }
    }
}
