import AppKit
import SwiftUI

/// 「专注音乐」独立窗口：工作音频播放、YouTube 链接一键下载与本地歌单管理
@MainActor
enum MusicWindow {

    private static var window: NSWindow?

    static func isMusicWindow(_ candidate: NSWindow) -> Bool {
        window === candidate
    }

    static var isVisibleOrStandalone: Bool {
        guard let window else { return true }
        return window.isVisible && window.occlusionState.contains(.visible)
    }

    static func open() {
        NSApp.activate(ignoringOtherApps: true)
        dismissMenuBarWindow()
        FocusMusicManager.shared.reloadLibrary()
        if let window {
            window.makeKeyAndOrderFront(nil)
            return
        }

        let root = MusicPlayerView(manager: FocusMusicManager.shared)
        let hosting = NSHostingView(rootView: root)
        hosting.sizingOptions = []
        let size = NSSize(width: MusicPlayerView.defaultWidth, height: MusicPlayerView.defaultHeight)
        hosting.frame = NSRect(origin: .zero, size: size)

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "gofree · 专注音乐"
        window.minSize = NSSize(width: 700, height: 400)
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
            if LunchNapWindow.isLunchNapWindow(candidate) { continue }
            if YiJinJingWindow.isYiJinJingWindow(candidate) { continue }
            candidate.orderOut(nil)
        }
    }
}
