import AppKit
import AVFoundation
import Foundation
import Observation

/// 午休 NSDR 单个引导阶段
struct LunchNapStage: Identifiable, Hashable {
    let id: Int
    let title: String
    let instruction: String
    let durationSeconds: Int

    var durationLabel: String {
        if durationSeconds >= 60 && durationSeconds % 60 == 0 {
            return "\(durationSeconds / 60) 分钟"
        }
        return "\(durationSeconds) 秒"
    }

    var videoResourceName: String {
        "nsdr-stage\(id)"
    }
}

/// 午休状态
enum LunchNapState: Equatable {
    case idle
    case running
    case paused
    case completed
}

/// 「午休 NSDR」独立功能管理器：20 分钟非睡眠深度休息 + 内置 528Hz 引导音频 + 可选每日午休提醒
@MainActor
@Observable
final class LunchNapManager {

    static let shared = LunchNapManager()

    static let totalDurationSeconds: Int = 1200
    static let audioResourceName = "nsdr-20min"
    static let audioFileExtension = "m4a"
    static let audioSubdirectory = "RestAudio"
    static let audioTitle = "20分鐘 Yoga Nidra NSDR 深度大休息"
    static let audioSubtitle = "靜心生活 · 528Hz 引导音乐"
    static let sourceURL = "https://www.youtube.com/watch?v=RNAEMcpQJGU"
    static let modelID = "nsdr-20min"

    static let stages: [LunchNapStage] = [
        LunchNapStage(
            id: 1,
            title: "靠椅平躺 · 戴上耳机",
            instruction: "找个舒适姿势靠椅或平躺，戴上耳机闭上眼睛，随 528Hz 引导音慢慢放下上午的思绪。",
            durationSeconds: 120
        ),
        LunchNapStage(
            id: 2,
            title: "放慢呼吸 · 神经降频",
            instruction: "跟随语音节奏深吸慢呼、拉长呼气时间，感受肩颈、眉心与下颌自然松沉下来。",
            durationSeconds: 180
        ),
        LunchNapStage(
            id: 3,
            title: "全身扫描 · 深度放空",
            instruction: "保持轻松觉察但不费力，随引导将注意力依次扫过身体各部位，进入深度修复态。",
            durationSeconds: 720
        ),
        LunchNapStage(
            id: 4,
            title: "轻柔唤醒 · 元气回血",
            instruction: "慢慢活动手指与脚趾，深吸一口气舒展身体，不带昏沉感地温和回到下午状态。",
            durationSeconds: 180
        )
    ]

    // MARK: - 播放与倒计时状态

    private(set) var state: LunchNapState = .idle
    private(set) var remainingSeconds: Int = LunchNapManager.totalDurationSeconds
    private(set) var isAudioPlaying: Bool = false
    private(set) var isMuted: Bool = false
    private(set) var completedTodayCount: Int = 0

    var volume: Double = 0.85 {
        didSet {
            let clamped = min(1, max(0, volume))
            if clamped != volume {
                volume = clamped
                return
            }
            defaults.set(clamped, forKey: DefaultsKey.volume)
            if !isMuted {
                audioPlayer?.volume = Float(clamped)
            }
        }
    }

    // MARK: - 每日午休提醒设置

    var reminderEnabled: Bool = false {
        didSet {
            defaults.set(reminderEnabled, forKey: DefaultsKey.reminderEnabled)
            syncTicker()
        }
    }

    var reminderHour: Int = 12 {
        didSet {
            defaults.set(reminderHour, forKey: DefaultsKey.reminderHour)
        }
    }

    var reminderMinute: Int = 30 {
        didSet {
            defaults.set(reminderMinute, forKey: DefaultsKey.reminderMinute)
        }
    }

    private var audioPlayer: AVAudioPlayer?
    private var ticker: Timer?
    private var tickerInterval: TimeInterval = 0
    private var started = false
    private var lastRemindedDayKey: String = ""

    private enum DefaultsKey {
        static let volume = "lunchNapVolume"
        static let completedDate = "lunchNapCompletedDate"
        static let completedCount = "lunchNapCompletedCount"
        static let reminderEnabled = "lunchNapReminderEnabled"
        static let reminderHour = "lunchNapReminderHour"
        static let reminderMinute = "lunchNapReminderMinute"
        static let lastRemindedDate = "lunchNapLastRemindedDate"
    }

    private let defaults: UserDefaults = {
        if let suite = ProcessInfo.processInfo.environment["GOFREE_DEFAULTS_SUITE"], !suite.isEmpty,
           let scoped = UserDefaults(suiteName: suite) {
            return scoped
        }
        return .standard
    }()

    private init() {
        if defaults.object(forKey: DefaultsKey.volume) != nil {
            volume = min(1, max(0, defaults.double(forKey: DefaultsKey.volume)))
        }
        reminderEnabled = defaults.bool(forKey: DefaultsKey.reminderEnabled)
        if defaults.object(forKey: DefaultsKey.reminderHour) != nil {
            reminderHour = defaults.integer(forKey: DefaultsKey.reminderHour)
        }
        if defaults.object(forKey: DefaultsKey.reminderMinute) != nil {
            reminderMinute = defaults.integer(forKey: DefaultsKey.reminderMinute)
        }
        lastRemindedDayKey = defaults.string(forKey: DefaultsKey.lastRemindedDate) ?? ""
        loadTodayCount()
    }

    // MARK: - 派生属性

    var isActive: Bool {
        state == .running || state == .paused
    }

    var isRunning: Bool {
        state == .running
    }

    var elapsedSeconds: Int {
        max(0, Self.totalDurationSeconds - remainingSeconds)
    }

    var progress: Double {
        guard Self.totalDurationSeconds > 0 else { return 1 }
        return min(1, max(0, Double(elapsedSeconds) / Double(Self.totalDurationSeconds)))
    }

    var formattedRemaining: String {
        Self.formatMMSS(remainingSeconds)
    }

    var formattedElapsed: String {
        Self.formatMMSS(elapsedSeconds)
    }

    var formattedTotal: String {
        Self.formatMMSS(Self.totalDurationSeconds)
    }

    var formattedReminderTime: String {
        String(format: "%02d:%02d", reminderHour, reminderMinute)
    }

    var currentStageIndex: Int {
        if state == .completed { return Self.stages.count - 1 }
        var acc = 0
        for (idx, stage) in Self.stages.enumerated() {
            acc += stage.durationSeconds
            if elapsedSeconds < acc {
                return idx
            }
        }
        return Self.stages.count - 1
    }

    var currentStage: LunchNapStage {
        Self.stages[currentStageIndex]
    }

    var currentStageRemainingSeconds: Int {
        if state == .completed { return 0 }
        var acc = 0
        for stage in Self.stages {
            acc += stage.durationSeconds
            if elapsedSeconds < acc {
                return max(0, acc - elapsedSeconds)
            }
        }
        return 0
    }

    var currentStageProgress: Double {
        if state == .completed { return 1 }
        let stage = currentStage
        guard stage.durationSeconds > 0 else { return 1 }
        let done = stage.durationSeconds - currentStageRemainingSeconds
        return min(1, max(0, Double(done) / Double(stage.durationSeconds)))
    }

    var formattedStageRemaining: String {
        let s = max(0, currentStageRemainingSeconds)
        if s >= 60 {
            return Self.formatMMSS(s)
        }
        return "\(s)s"
    }

    static func formatMMSS(_ seconds: Int) -> String {
        let s = max(0, seconds)
        return String(format: "%02d:%02d", s / 60, s % 60)
    }

    // MARK: - 生命周期

    func start() {
        guard !started else { return }
        started = true
        loadTodayCount()
        syncTicker()
        checkDailyReminder()
    }

    // MARK: - 午休控制

    /// 开始 20 分钟 NSDR 午休并播放引导音乐
    func startNap(autoplayAudio: Bool = true) {
        stopAudio()
        remainingSeconds = Self.totalDurationSeconds
        state = .running
        syncTicker()
        if autoplayAudio {
            startAudio(at: 0)
        }
    }

    /// 暂停或继续午休（同步暂停/继续引导音乐）
    func togglePause() {
        switch state {
        case .running:
            state = .paused
            audioPlayer?.pause()
            isAudioPlaying = false
            syncTicker()
        case .paused:
            state = .running
            syncTicker()
            if let player = audioPlayer {
                player.play()
                isAudioPlaying = player.isPlaying
            } else {
                startAudio(at: TimeInterval(elapsedSeconds))
            }
        case .idle, .completed:
            startNap()
        }
    }

    /// 拖动/跳转午休进度（同步倒计时与引导音乐位置）
    func seek(to targetElapsed: Double) {
        let clamped = min(Double(Self.totalDurationSeconds - 1), max(0, targetElapsed))
        remainingSeconds = max(1, Self.totalDurationSeconds - Int(clamped.rounded()))
        if state == .idle || state == .completed {
            state = .paused
        }
        syncTicker()
        if let player = audioPlayer {
            let audioTarget = min(max(0, clamped), max(0, player.duration - 0.5))
            player.currentTime = audioTarget
        }
    }

    /// 静音/取消静音
    func toggleMute() {
        isMuted.toggle()
        audioPlayer?.volume = isMuted ? 0 : Float(volume)
    }

    /// 提前完成或自然结束午休
    func finishNap() {
        stopAudio()
        remainingSeconds = 0
        if state != .completed {
            state = .completed
            incrementTodayCount()
            if AppSettings.shared.restSoundEnabled {
                playGentleSound(named: "Tink")
            }
        }
        syncTicker()
    }

    /// 重置回到未开始状态
    func stopNap() {
        stopAudio()
        state = .idle
        remainingSeconds = Self.totalDurationSeconds
        syncTicker()
    }

    /// 预览截图辅助：模拟正在午休中
    func previewPopulate(elapsedSeconds: Int) {
        stopAudio()
        let clamped = min(Self.totalDurationSeconds - 1, max(0, elapsedSeconds))
        remainingSeconds = Self.totalDurationSeconds - clamped
        state = .running
    }

    // MARK: - 音频播放

    private func startAudio(at offset: TimeInterval) {
        // 开始 NSDR 引导时自动暂停工作专注音乐，避免串音
        if FocusMusicManager.shared.isPlaying {
            FocusMusicManager.shared.togglePlayPause()
        }

        let url = Bundle.main.url(
            forResource: Self.audioResourceName,
            withExtension: Self.audioFileExtension,
            subdirectory: Self.audioSubdirectory
        ) ?? Bundle.main.url(
            forResource: Self.audioResourceName,
            withExtension: Self.audioFileExtension
        )

        guard let url, let player = try? AVAudioPlayer(contentsOf: url) else {
            isAudioPlaying = false
            return
        }
        player.volume = isMuted ? 0 : Float(volume)
        player.prepareToPlay()
        if offset > 0 && offset < player.duration {
            player.currentTime = offset
        }
        player.play()
        audioPlayer = player
        isAudioPlaying = player.isPlaying
    }

    private func stopAudio() {
        audioPlayer?.stop()
        audioPlayer = nil
        isAudioPlaying = false
    }

    private func playGentleSound(named name: String) {
        if let sound = NSSound(named: NSSound.Name(name)) {
            sound.volume = 0.45
            sound.play()
        }
    }

    // MARK: - 定时器

    private func syncTicker() {
        let desiredInterval: TimeInterval
        let desiredTolerance: TimeInterval
        if state == .running {
            desiredInterval = 1
            desiredTolerance = 0.15
        } else if started && reminderEnabled {
            desiredInterval = 30
            desiredTolerance = 5.0
        } else {
            ticker?.invalidate()
            ticker = nil
            tickerInterval = 0
            return
        }

        if ticker != nil, tickerInterval == desiredInterval {
            return
        }

        ticker?.invalidate()
        tickerInterval = desiredInterval
        let timer = Timer(timeInterval: desiredInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        timer.tolerance = desiredTolerance
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }

    private func tick() {
        refreshTodayCountIfNeeded()

        if state == .running {
            if let player = audioPlayer {
                isAudioPlaying = player.isPlaying
            }
            if remainingSeconds > 1 {
                remainingSeconds -= 1
            } else {
                finishNap()
            }
            return
        }

        // 检查每日午休提醒
        checkDailyReminder()
    }

    private func checkDailyReminder() {
        guard reminderEnabled, state == .idle else { return }
        let today = Self.todayKey()
        guard lastRemindedDayKey != today else { return }

        let comps = Calendar.current.dateComponents([.hour, .minute], from: Date())
        guard comps.hour == reminderHour, comps.minute == reminderMinute else { return }

        if AppSettings.shared.restSuppressWhenCasting, ScreenSharingDetector.currentStatus().isCasting {
            return
        }

        lastRemindedDayKey = today
        defaults.set(today, forKey: DefaultsKey.lastRemindedDate)
        if AppSettings.shared.restSoundEnabled {
            playGentleSound(named: "Glass")
        }
        LunchNapWindow.open()
    }

    // MARK: - 今日计数持久化

    private static func todayKey() -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return "\(comps.year ?? 0)-\(comps.month ?? 0)-\(comps.day ?? 0)"
    }

    private func loadTodayCount() {
        let today = Self.todayKey()
        if defaults.string(forKey: DefaultsKey.completedDate) == today {
            completedTodayCount = defaults.integer(forKey: DefaultsKey.completedCount)
        } else {
            completedTodayCount = 0
        }
    }

    func refreshTodayCountIfNeeded() {
        let today = Self.todayKey()
        if defaults.string(forKey: DefaultsKey.completedDate) != today, completedTodayCount != 0 {
            completedTodayCount = 0
        }
    }

    private func incrementTodayCount() {
        let today = Self.todayKey()
        if defaults.string(forKey: DefaultsKey.completedDate) != today {
            completedTodayCount = 1
        } else {
            completedTodayCount += 1
        }
        defaults.set(today, forKey: DefaultsKey.completedDate)
        defaults.set(completedTodayCount, forKey: DefaultsKey.completedCount)
    }
}
