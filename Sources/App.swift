import SwiftUI
import AppKit
import Combine

@main
enum GofreeMain {
    static func main() {
        let arguments = CommandLine.arguments
        if arguments.count > 1, arguments[1].hasPrefix("--") {
            let exitCode = MainActor.assumeIsolated { CLIRunner.run() }
            if let exitCode { exit(exitCode) }
        }
        ensureDefaultMenuBarPosition()
        GofreeApp.main()
    }

    /// 首次启动时将菜单栏状态项默认排在第三方图标最右侧（紧贴系统控制中心/时钟左侧）；
    /// 若用户后续按住 ⌘ 手动拖动，macOS 会覆盖该键，不再干预。
    // shortcut: 依赖 MenuBarExtra 未命名状态项默认 autosaveName ("Item-0")，若未来 macOS 更改键名则需改用显式 NSStatusItem.autosaveName
    private static func ensureDefaultMenuBarPosition() {
        let key = "NSStatusItem Preferred Position Item-0"
        if UserDefaults.standard.object(forKey: key) == nil {
            UserDefaults.standard.set(1.0, forKey: key)
        }
    }
}

struct GofreeApp: App {
    @State private var store = AlmanacStore()
    @State private var calendarService = CalendarService.shared
    @State private var musicManager = FocusMusicManager.shared
    @State private var napManager = LunchNapManager.shared
    @State private var yijinjingManager = YiJinJingManager.shared
    @State private var now = Date()
    @State private var showsMore = false

    private let minuteTimer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    init() {
        // 启动时套用保存的外观（跟随系统 / 浅色 / 深色）
        AppSettings.apply(AppSettings.shared.appearance)
        // 启动定时休息与午休提醒调度
        RestReminderManager.shared.start()
        LunchNapManager.shared.start()
        // 调试用：GOFREE_OPEN_ON_LAUNCH=settings / divine / rest / rest-popup / nap / music，启动即开对应窗口
        // （两月视图需要 store，这里拿不到，就不支持了）
        if let target = ProcessInfo.processInfo.environment["GOFREE_OPEN_ON_LAUNCH"] {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                switch target {
                case "settings": SettingsWindow.open()
                case "divine": DivinationWindow.open()
                case "rest": RestWindow.open()
                case "rest-popup": RestReminderManager.shared.triggerNow(playSound: false)
                case "nap": LunchNapWindow.open()
                case "yijinjing": YiJinJingWindow.open()
                case "music": MusicWindow.open()
                default: break
                }
            }
        }
    }

    var body: some Scene {
        MenuBarExtra {
            PopoverView(
                store: store,
                calendarService: calendarService,
                onQuit: { NSApp.terminate(nil) },
                showsMore: $showsMore
            )
        } label: {
            HStack(spacing: 4) {
                if napManager.isRunning {
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 11, weight: .semibold))
                } else if yijinjingManager.isRunning {
                    Image(systemName: "figure.martial.arts")
                        .font(.system(size: 11, weight: .semibold))
                } else if musicManager.isPlaying {
                    Image(systemName: "waveform")
                        .font(.system(size: 11, weight: .semibold))
                }
                Text(Self.statusText(for: now))
            }
            .onReceive(minuteTimer) { tick in
                now = tick
                store.refreshToday()   // 跨天时跟上今天的月份与选中日
            }
        }
        .menuBarExtraStyle(.window)
    }

    /// 菜单栏文字，例如 "9/19 周六"
    static func statusText(for date: Date) -> String {
        let calendar = Calendar.gregorianMondayFirst
        let day = calendar.component(.day, from: date)
        let month = calendar.component(.month, from: date)
        return "\(month)/\(day) \(shortWeekday(date))"
    }

    static func shortWeekday(_ date: Date) -> String {
        let names = ["", "周一", "周二", "周三", "周四", "周五", "周六", "周日"]
        return names[max(1, min(7, date.isoWeekdayMondayFirst))]
    }
}