import AppKit
import AVFoundation
import Foundation
import Observation

/// 易筋经十二式单个招式定义
struct YiJinJingPosture: Identifiable, Hashable {
    let id: Int
    let modelID: String
    let name: String
    let shortName: String
    let benefit: String
    let visualCue: String
    let instruction: String
    let breathCue: String
    let spokenGuide: String

    var indexLabel: String {
        String(format: "%02d", id)
    }
}

/// 易筋经练功状态
enum YiJinJingState: Equatable {
    case idle
    case running
    case paused
    case completed
}

/// 左侧展示模式：实拍动图（GIF/静图） vs 可 360° 拖拽的 3D 模型
enum YiJinJingVisualMode: String, CaseIterable, Identifiable {
    case photo
    case model3D

    var id: String { rawValue }

    var label: String {
        switch self {
        case .photo: return "实拍动图"
        case .model3D: return "3D 视角"
        }
    }

    var icon: String {
        switch self {
        case .photo: return "play.circle"
        case .model3D: return "cube.transparent"
        }
    }
}

/// 「易筋经十二式」独立引导管理器：支持整套自动跟练、单式切换、呼吸节拍、语音口令播报与每日打卡
@MainActor
@Observable
final class YiJinJingManager {

    static let shared = YiJinJingManager()

    static let durationOptions: [Int] = [30, 60, 90]

    static let postures: [YiJinJingPosture] = [
        YiJinJingPosture(
            id: 1,
            modelID: "yjj-01",
            name: "韦驮献杵第一势",
            shortName: "韦驮献杵一",
            benefit: "静心调息",
            visualCue: "立身中正 · 双手胸前合十沉肩坠肘",
            instruction: "两脚并步或与肩同宽站立，脊柱中正；两臂自侧前方缓缓合拢，双手于胸前膻中穴合十，沉肩坠肘、目视前方，平稳呼吸定心神。",
            breathCue: "吸气立身 · 呼气沉肩",
            spokenGuide: "第一势，韦驮献杵第一势。立身中正，双手胸前合十，沉肩坠肘，平缓呼吸。"
        ),
        YiJinJingPosture(
            id: 2,
            modelID: "yjj-02",
            name: "韦驮献杵第二势",
            shortName: "韦驮献杵二",
            benefit: "开胸展背",
            visualCue: "两臂平举成一字 · 立掌向外撑劲",
            instruction: "左脚向左开步与肩同宽，两掌自胸前向左右两侧缓缓平推展开成「一」字，随后立掌坐腕、掌根外撑，感受胸廓打开与双臂筋脉拉伸。",
            breathCue: "吸气展臂 · 呼气立掌外撑",
            spokenGuide: "第二势，韦驮献杵第二势。两臂侧平举成一字，立掌坐腕，向外缓撑。"
        ),
        YiJinJingPosture(
            id: 3,
            modelID: "yjj-03",
            name: "韦驮献杵第三势",
            shortName: "韦驮献杵三",
            benefit: "舒展三焦",
            visualCue: "双掌托天 · 提踵上拔拉长脊柱",
            instruction: "双掌自两侧上举至头顶上方，掌心向上如托天门，同时缓缓提起脚跟、脊柱向上拔伸；呼气时脚跟轻落、双臂放松微降，反复随呼吸起伏。",
            breathCue: "吸气托天提踵 · 呼气落跟松沉",
            spokenGuide: "第三势，韦驮献杵第三势。双掌上托如擎天，吸气提踵拔伸，呼气轻落脚跟。"
        ),
        YiJinJingPosture(
            id: 4,
            modelID: "yjj-04",
            name: "摘星换斗势",
            shortName: "摘星换斗",
            benefit: "强腰壮肾",
            visualCue: "单掌擎天仰望掌心 · 另手背贴命门",
            instruction: "右臂上举屈肘微弧、掌心向下如摘星辰，目视右掌心；同时左手背轻贴后腰命门处，腰部微旋拉伸侧肋；呼吸 2 次后左右交替练习。",
            breathCue: "吸气上举仰望 · 呼气旋腰放松",
            spokenGuide: "第四势，摘星换斗势。单掌上举仰望掌心，另手背贴后腰命门，左右交替。"
        ),
        YiJinJingPosture(
            id: 5,
            modelID: "yjj-05",
            name: "倒拽九牛尾势",
            shortName: "倒拽九牛尾",
            benefit: "松解肩胛",
            visualCue: "弓步前后拉拽 · 旋腕握拳展肩背",
            instruction: "迈步成前弓步，前臂向前上方伸展、后臂向后下方拉拽，双手旋腕握拳如倒拽牛尾，同时轻转头看前拳，充分挤压与放松肩胛，左右交替。",
            breathCue: "吸气伸展 · 呼气沉肩后拽",
            spokenGuide: "第五势，倒拽九牛尾势。前弓步前后对拉，旋腕握拳，充分松解肩胛，左右交替。"
        ),
        YiJinJingPosture(
            id: 6,
            modelID: "yjj-06",
            name: "出爪亮翅势",
            shortName: "出爪亮翅",
            benefit: "宣发肺气",
            visualCue: "荷叶掌前推亮翅 · 展胸回拉收气",
            instruction: "双手握拳收于两肋，随后变荷叶掌立腕向前缓缓推出，指尖向上、双目平视；吸气时变拳回拉至两肋并展开胸廓，呼气再前推，反复开合。",
            breathCue: "吸气扩胸回拉 · 呼气立掌前推",
            spokenGuide: "第六势，出爪亮翅势。立掌缓慢前推，吸气扩胸回拉至两肋，宣发肺气。"
        ),
        YiJinJingPosture(
            id: 7,
            modelID: "yjj-07",
            name: "九鬼拔马刀势",
            shortName: "九鬼拔马刀",
            benefit: "松解颈椎",
            visualCue: "单臂抱头旋颈转腰 · 另手背贴脊背",
            instruction: "右臂经头顶绕过轻抱左耳，左手背尽量上贴肩胛间脊背；吸气展胸转腰向左后方扭转，呼气回正松解颈椎与胸椎僵硬，左右交替进行。",
            breathCue: "吸气展胸扭转 · 呼气回正松颈",
            spokenGuide: "第七势，九鬼拔马刀势。单臂绕头轻抱对侧耳，另手背贴脊背，缓慢转腰松颈，左右交替。"
        ),
        YiJinJingPosture(
            id: 8,
            modelID: "yjj-08",
            name: "三盘落地势",
            shortName: "三盘落地",
            benefit: "强健下肢",
            visualCue: "马步下蹲按掌 · 起身翻掌托举",
            instruction: "两脚宽开站立，呼气时屈膝下蹲成马步，双掌心向下缓缓下按（可轻吐「嗨」音）；吸气时翻掌向上如托重物缓缓起身，稳固下盘与核心。",
            breathCue: "呼气下蹲按掌 · 吸气托掌起身",
            spokenGuide: "第八势，三盘落地势。开步屈膝下蹲按掌，吸气翻掌托举缓缓起身。"
        ),
        YiJinJingPosture(
            id: 9,
            modelID: "yjj-09",
            name: "青龙探爪势",
            shortName: "青龙探爪",
            benefit: "疏肝理气",
            visualCue: "侧身探爪划弧俯身 · 伸展两胁侧腰",
            instruction: "右手变龙爪向左侧前方探出，随后俯身向左下方划弧扫至右脚侧再缓缓起身，充分拉伸侧腰与两胁经脉；完成一侧后换左手向右侧探爪交替。",
            breathCue: "吸气侧探 · 呼气划弧俯身",
            spokenGuide: "第九势，青龙探爪势。侧身探爪向对侧划弧俯身，舒展两胁侧腰，左右交替。"
        ),
        YiJinJingPosture(
            id: 10,
            modelID: "yjj-10",
            name: "卧虎扑食势",
            shortName: "卧虎扑食",
            benefit: "伸展任督",
            visualCue: "弓步前扑抬头塌腰 · 舒展脊柱前侧",
            instruction: "成大弓步，上身前俯、双手指尖着地或扶膝支撑，同时昂首抬头、塌腰挺胸如卧虎扑食；保持 2 次深呼吸感受腰背舒展，再换另一侧弓步。",
            breathCue: "吸气抬头塌腰 · 呼气沉髋放松",
            spokenGuide: "第十势，卧虎扑食势。成大弓步前扑，抬头塌腰舒展脊柱，左右交替。"
        ),
        YiJinJingPosture(
            id: 11,
            modelID: "yjj-11",
            name: "打躬势",
            shortName: "打躬势",
            benefit: "活络督脉",
            visualCue: "双手抱枕鸣天鼓 · 逐节俯身卷脊",
            instruction: "两手捂耳轻抱后脑，从颈椎、胸椎到腰椎一节一节缓慢向下卷曲俯身（量力而行，膝盖可微屈）；呼气放松背部，吸气再自下而上逐节卷起还原。",
            breathCue: "呼气逐节卷脊俯身 · 吸气逐节直起",
            spokenGuide: "第十一势，打躬势。双手抱后脑，逐节缓慢俯身卷脊，再逐节温和卷起。"
        ),
        YiJinJingPosture(
            id: 12,
            modelID: "yjj-12",
            name: "掉尾势",
            shortName: "掉尾势",
            benefit: "通调收功",
            visualCue: "交叉双手下按前推 · 抬头摆尾归元",
            instruction: "十指交叉翻掌向下俯身轻按，抬头目视前方，同时臀部左右轻微摆动如鱼掉尾，通调全身气血；最后缓缓直身、双臂回收叠于丹田静息收功。",
            breathCue: "呼气下按抬头 · 吸气回身收功",
            spokenGuide: "第十二势，掉尾势。十指交叉俯身下按，抬头微摆尾闾，最后直身收功归元。"
        )
    ]

    // MARK: - 练习状态

    private(set) var state: YiJinJingState = .idle
    /// 当前选中或正在练习的招式下标（0...11）
    private(set) var currentIndex: Int = 0
    /// 当前招式剩余秒数
    private(set) var remainingSeconds: Int = 60
    /// 本轮已完成的招式 ID 集合
    private(set) var completedPostureIDs: Set<Int> = []
    /// 呼吸节拍累计秒数（4s 吸气 / 6s 呼气）
    private(set) var breathTick: Int = 0
    /// 今日已完成整套次数
    private(set) var completedTodayCount: Int = 0

    /// 每式时长（秒）：30 / 60 / 90
    var secondsPerPosture: Int = 60 {
        didSet {
            defaults.set(secondsPerPosture, forKey: DefaultsKey.secondsPerPosture)
            if state == .idle || state == .completed {
                remainingSeconds = secondsPerPosture
            }
        }
    }

    /// 招式切换时语音播报口令（离屏跟练超实用）
    var voiceGuideEnabled: Bool = true {
        didSet {
            defaults.set(voiceGuideEnabled, forKey: DefaultsKey.voiceGuideEnabled)
            if !voiceGuideEnabled {
                speechSynthesizer.stopSpeaking(at: .immediate)
            }
        }
    }

    /// 左侧展示模式（实拍图 / 3D 视角）
    var visualMode: YiJinJingVisualMode = .photo {
        didSet {
            defaults.set(visualMode.rawValue, forKey: DefaultsKey.visualMode)
        }
    }

    private var ticker: Timer?
    private let speechSynthesizer = AVSpeechSynthesizer()

    private enum DefaultsKey {
        static let secondsPerPosture = "yijinjingSecondsPerPosture"
        static let voiceGuideEnabled = "yijinjingVoiceGuideEnabled"
        static let visualMode = "yijinjingVisualMode"
        static let completedDate = "yijinjingCompletedDate"
        static let completedCount = "yijinjingCompletedCount"
    }

    private let defaults: UserDefaults = {
        if let suite = ProcessInfo.processInfo.environment["GOFREE_DEFAULTS_SUITE"], !suite.isEmpty,
           let scoped = UserDefaults(suiteName: suite) {
            return scoped
        }
        return .standard
    }()

    private init() {
        let savedSec = defaults.integer(forKey: DefaultsKey.secondsPerPosture)
        if Self.durationOptions.contains(savedSec) {
            secondsPerPosture = savedSec
        }
        if defaults.object(forKey: DefaultsKey.voiceGuideEnabled) != nil {
            voiceGuideEnabled = defaults.bool(forKey: DefaultsKey.voiceGuideEnabled)
        }
        if let rawMode = defaults.string(forKey: DefaultsKey.visualMode),
           let mode = YiJinJingVisualMode(rawValue: rawMode) {
            visualMode = mode
        }
        remainingSeconds = secondsPerPosture
        loadTodayCount()
    }

    /// 加载某式内置循环实拍动图（GIF，兼容子目录与扁平资源路径）
    static func gifURL(for modelID: String) -> URL? {
        Bundle.main.url(forResource: modelID, withExtension: "gif", subdirectory: "YiJinJingPhotos")
            ?? Bundle.main.url(forResource: modelID, withExtension: "gif")
    }

    /// 加载某式内置写实棚拍图（兼容子目录与扁平资源路径）
    static func photoImage(for modelID: String) -> NSImage? {
        let url = Bundle.main.url(forResource: modelID, withExtension: "jpg", subdirectory: "YiJinJingPhotos")
            ?? Bundle.main.url(forResource: modelID, withExtension: "jpg")
        guard let url else { return nil }
        return NSImage(contentsOf: url)
    }

    // MARK: - 派生属性

    var currentPosture: YiJinJingPosture {
        Self.postures[min(max(0, currentIndex), Self.postures.count - 1)]
    }

    var isActive: Bool {
        state == .running || state == .paused
    }

    var isRunning: Bool {
        state == .running
    }

    var totalSessionSeconds: Int {
        Self.postures.count * secondsPerPosture
    }

    var totalRemainingSeconds: Int {
        switch state {
        case .idle:
            return totalSessionSeconds
        case .completed:
            return 0
        case .running, .paused:
            let remainingPostures = max(0, Self.postures.count - 1 - currentIndex)
            return remainingSeconds + remainingPostures * secondsPerPosture
        }
    }

    var postureProgress: Double {
        guard secondsPerPosture > 0 else { return 1 }
        if state == .completed { return 1 }
        if state == .idle { return 0 }
        let elapsed = max(0, secondsPerPosture - remainingSeconds)
        return min(1, max(0, Double(elapsed) / Double(secondsPerPosture)))
    }

    var formattedPostureRemaining: String {
        Self.formatMMSS(remainingSeconds)
    }

    var formattedTotalRemaining: String {
        Self.formatMMSS(totalRemainingSeconds)
    }

    var totalMinutesLabel: String {
        let mins = totalSessionSeconds / 60
        return "\(mins) 分钟"
    }

    /// 呼吸节拍状态（每 10 秒一轮：前 4 秒吸气，后 6 秒呼气）
    var breathPhaseLabel: String {
        let mod = breathTick % 10
        if mod < 4 {
            return "缓吸 · \(4 - mod)s"
        } else {
            return "慢呼 · \(10 - mod)s"
        }
    }

    var isInhaling: Bool {
        (breathTick % 10) < 4
    }

    static func formatMMSS(_ seconds: Int) -> String {
        let s = max(0, seconds)
        return String(format: "%02d:%02d", s / 60, s % 60)
    }

    // MARK: - 交互控制

    /// 点击选择某一式（未开始时切换预览；跟练中则直接跳到该式继续练）
    func selectPosture(at index: Int) {
        let clamped = min(max(0, index), Self.postures.count - 1)
        currentIndex = clamped
        remainingSeconds = secondsPerPosture
        breathTick = 0
        if state == .running {
            speakCurrentPosture()
        } else if state == .completed {
            state = .idle
        }
    }

    /// 开始整套跟练或暂停/继续
    func toggleStartPause() {
        switch state {
        case .idle:
            completedPostureIDs = []
            remainingSeconds = secondsPerPosture
            breathTick = 0
            state = .running
            startTicker()
            speakCurrentPosture()
        case .completed:
            currentIndex = 0
            completedPostureIDs = []
            remainingSeconds = secondsPerPosture
            breathTick = 0
            state = .running
            startTicker()
            speakCurrentPosture()
        case .running:
            state = .paused
            ticker?.invalidate()
            ticker = nil
            speechSynthesizer.stopSpeaking(at: .immediate)
        case .paused:
            state = .running
            startTicker()
        }
    }

    /// 上一式
    func previousPosture() {
        guard currentIndex > 0 else { return }
        selectPosture(at: currentIndex - 1)
    }

    /// 下一式
    func nextPosture() {
        if state == .running || state == .paused {
            completedPostureIDs.insert(currentPosture.id)
        }
        if currentIndex + 1 < Self.postures.count {
            selectPosture(at: currentIndex + 1)
            if state == .running, AppSettings.shared.restSoundEnabled {
                playGentleSound(named: "Tink")
            }
        } else if isActive {
            finishPractice()
        }
    }

    /// 重置归零
    func resetPractice() {
        ticker?.invalidate()
        ticker = nil
        speechSynthesizer.stopSpeaking(at: .immediate)
        state = .idle
        currentIndex = 0
        completedPostureIDs = []
        remainingSeconds = secondsPerPosture
        breathTick = 0
    }

    /// 完成整套练习
    func finishPractice() {
        ticker?.invalidate()
        ticker = nil
        speechSynthesizer.stopSpeaking(at: .immediate)
        completedPostureIDs = Set(Self.postures.map(\.id))
        remainingSeconds = 0
        if state != .completed {
            state = .completed
            incrementTodayCount()
            if AppSettings.shared.restSoundEnabled {
                playGentleSound(named: "Glass")
            }
            if voiceGuideEnabled {
                speakText("易筋经十二式功德圆满，双手叠放丹田，平稳呼吸收功。")
            }
        }
    }

    /// 预览截图辅助
    func previewPopulate(postureIndex: Int = 2, elapsedSeconds: Int = 18) {
        ticker?.invalidate()
        ticker = nil
        speechSynthesizer.stopSpeaking(at: .immediate)
        currentIndex = min(max(0, postureIndex), Self.postures.count - 1)
        completedPostureIDs = Set(Self.postures.prefix(currentIndex).map(\.id))
        remainingSeconds = max(1, secondsPerPosture - elapsedSeconds)
        breathTick = 2
        state = .running
    }

    // MARK: - 内部调度与语音播报

    private func startTicker() {
        ticker?.invalidate()
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        timer.tolerance = 0.15
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }

    private func tick() {
        refreshTodayCountIfNeeded()
        guard state == .running else { return }

        breathTick += 1
        if remainingSeconds > 1 {
            remainingSeconds -= 1
        } else {
            completedPostureIDs.insert(currentPosture.id)
            if currentIndex + 1 < Self.postures.count {
                currentIndex += 1
                remainingSeconds = secondsPerPosture
                breathTick = 0
                if AppSettings.shared.restSoundEnabled {
                    playGentleSound(named: "Tink")
                }
                speakCurrentPosture()
            } else {
                finishPractice()
            }
        }
    }

    private func speakCurrentPosture() {
        guard voiceGuideEnabled else { return }
        speakText(currentPosture.spokenGuide)
    }

    private func speakText(_ text: String) {
        speechSynthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = 0.48
        utterance.volume = 0.85
        speechSynthesizer.speak(utterance)
    }

    private func playGentleSound(named name: String) {
        if let sound = NSSound(named: NSSound.Name(name)) {
            sound.volume = 0.45
            sound.play()
        }
    }

    // MARK: - 今日打卡持久化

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

    private func refreshTodayCountIfNeeded() {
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
