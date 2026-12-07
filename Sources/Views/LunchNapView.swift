import AppKit
import SwiftUI

/// 「午休 NSDR」独立主界面（横向双栏布局）：左栏 4 阶段真人视频舞台与 528Hz 引导播放器，右栏倒计时控制与 4 阶段进度，底部单行每日午休提醒
struct LunchNapView: View {
    @Bindable var manager: LunchNapManager
    @State private var previewStageIndex: Int = 0

    static let defaultWidth: CGFloat = 760
    static let defaultHeight: CGFloat = 468

    private var displayedStageIndex: Int {
        if manager.state == .completed {
            return LunchNapManager.stages.count - 1
        }
        if manager.isActive {
            return manager.currentStageIndex
        }
        return min(max(0, previewStageIndex), LunchNapManager.stages.count - 1)
    }

    private let reminderPresets: [(label: String, hour: Int, minute: Int)] = [
        ("12:00", 12, 0),
        ("12:30", 12, 30),
        ("13:00", 13, 0),
        ("13:30", 13, 30)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            topHeader

            HStack(alignment: .top, spacing: 12) {
                // 左栏：4 阶段真人无缝循环视频舞台 + 引导音频播放器
                VStack(spacing: 12) {
                    RestStepVideoView(
                        items: LunchNapManager.stages.map {
                            RestVideoStageItem(
                                id: $0.id,
                                title: $0.title,
                                durationLabel: $0.durationLabel,
                                resourceName: $0.videoResourceName
                            )
                        },
                        stepIndex: displayedStageIndex,
                        tint: Theme.work,
                        icon: "moon.stars.fill",
                        unitLabel: "阶段",
                        fallbackCue: "戴上耳机闭眼靠椅 · 跟随 20 分钟 NSDR 语音与 528Hz 音乐",
                        showsMuteToggle: false,
                        height: 222,
                        onSelectStep: manager.isActive ? nil : { previewStageIndex = $0 }
                    )

                    audioPlayerCard
                }
                .frame(maxWidth: .infinity)

                // 右栏：倒计时控制卡 + 4 阶段引导
                VStack(spacing: 12) {
                    timerControlCard
                    stagesCard
                }
                .frame(maxWidth: .infinity)
            }

            reminderBar
        }
        .padding(16)
        .frame(width: Self.defaultWidth, alignment: .topLeading)
        .background(Theme.divineSurface)
    }

    // MARK: - 顶部标题栏

    private var topHeader: some View {
        HStack(spacing: 8) {
            HStack(spacing: 5) {
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 10.5, weight: .semibold))
                Text("NSDR · 非睡眠深度休息")
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(Theme.work)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background {
                Capsule(style: .continuous)
                    .fill(Theme.work.opacity(0.14))
            }

            if manager.completedTodayCount > 0 {
                Text("今日已午休 \(manager.completedTodayCount) 次")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(Theme.jieqi)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3.5)
                    .background {
                        Capsule(style: .continuous)
                            .fill(Theme.jieqi.opacity(0.13))
                    }
            }

            Spacer(minLength: 6)

            Text("20 分钟 · Yoga Nidra 瑜伽睡眠法")
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
        }
    }

    // MARK: - 右上：倒计时与主操作卡

    private var timerControlCard: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(Theme.innerFill, lineWidth: 4.5)
                    Circle()
                        .trim(from: 0, to: manager.state == .idle ? 0 : manager.progress)
                        .stroke(
                            manager.state == .completed ? Theme.jieqi : Theme.work,
                            style: StrokeStyle(lineWidth: 4.5, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.35), value: manager.progress)

                    if manager.state == .completed {
                        Image(systemName: "checkmark")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Theme.jieqi)
                    } else {
                        Text(manager.formattedRemaining)
                            .font(.system(size: 14.5, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(Color.primary)
                            .contentTransition(.numericText())
                    }
                }
                .frame(width: 58, height: 58)

                VStack(alignment: .leading, spacing: 3) {
                    Text(statusHeadline)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.primary)
                        .lineLimit(1)
                    Text(statusSubtitle)
                        .font(.system(size: 10.5))
                        .foregroundStyle(Theme.textSecondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .monospacedDigit()
                }
            }

            HStack(spacing: 8) {
                Button {
                    manager.togglePause()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: primaryButtonIcon)
                            .font(.system(size: 10.5, weight: .bold))
                        Text(primaryButtonTitle)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 32)
                    .background {
                        RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                            .fill(manager.state == .completed ? Theme.jieqi : Theme.work)
                    }
                }
                .buttonStyle(.plain)
                .pointerCursor()

                if manager.isActive {
                    Button {
                        manager.finishNap()
                    } label: {
                        Text("提前完成")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Theme.work)
                            .padding(.horizontal, 11)
                            .frame(height: 32)
                            .background {
                                RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                                    .fill(Theme.work.opacity(0.13))
                            }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()

                    Button {
                        manager.stopNap()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Theme.textSecondary)
                            .frame(width: 32, height: 32)
                            .background {
                                RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                                    .fill(Theme.innerFill)
                            }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                    .help("重置午休")
                }
            }
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.divineCard)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Theme.divineCardStroke, lineWidth: 0.8)
        }
    }

    private var statusHeadline: String {
        switch manager.state {
        case .idle:
            return "午休 NSDR 20 分钟深度大休息"
        case .running:
            return "正在午休 · \(manager.currentStage.title)"
        case .paused:
            return "午休已暂停"
        case .completed:
            return "午休完成，精力已回满"
        }
    }

    private var statusSubtitle: String {
        switch manager.state {
        case .idle:
            return "不必强求睡着，戴上耳机随 528Hz 引导音放松全身，醒来不昏沉。"
        case .running:
            return "第 \(manager.currentStageIndex + 1)/\(LunchNapManager.stages.count) 阶段 · 本段剩余 \(manager.formattedStageRemaining)"
        case .paused:
            return "已进行 \(manager.formattedElapsed)，点击继续将同步恢复倒计时与音乐。"
        case .completed:
            return "大脑已完成深度修复，慢慢伸个懒腰，轻盈开启下午时段。"
        }
    }

    private var primaryButtonIcon: String {
        switch manager.state {
        case .idle: return "headphones"
        case .running: return "pause.fill"
        case .paused: return "play.fill"
        case .completed: return "arrow.clockwise"
        }
    }

    private var primaryButtonTitle: String {
        switch manager.state {
        case .idle: return "开始 NSDR 午休 · 20 分钟"
        case .running: return "暂停午休"
        case .paused: return "继续午休"
        case .completed: return "再来一次 20 分钟"
        }
    }

    // MARK: - 左下：引导音频播放器卡

    private var audioPlayerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: manager.isAudioPlaying ? "waveform" : "music.note")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.work)
                    .frame(width: 28, height: 28)
                    .background {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(Theme.work.opacity(0.14))
                    }

                VStack(alignment: .leading, spacing: 1.5) {
                    Text(LunchNapManager.audioTitle)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(Color.primary)
                        .lineLimit(1)
                    Text("\(LunchNapManager.audioSubtitle) · 离线内置")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textTertiary)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)
            }

            VStack(spacing: 3) {
                Slider(
                    value: Binding(
                        get: { Double(manager.elapsedSeconds) },
                        set: { manager.seek(to: $0) }
                    ),
                    in: 0...Double(max(1, LunchNapManager.totalDurationSeconds - 1))
                )
                .controlSize(.mini)
                .tint(Theme.work)

                HStack {
                    Text(manager.formattedElapsed)
                    Spacer()
                    Text(manager.formattedTotal)
                }
                .font(.system(size: 9.5, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
                .monospacedDigit()
            }

            HStack(spacing: 8) {
                Button {
                    manager.toggleMute()
                } label: {
                    Image(systemName: manager.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(manager.isMuted ? Theme.textTertiary : Theme.work)
                        .frame(width: 24, height: 22)
                        .background {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(Theme.innerFill)
                        }
                }
                .buttonStyle(.plain)
                .pointerCursor()
                .help(manager.isMuted ? "取消静音" : "静音")

                Slider(value: $manager.volume, in: 0...1)
                    .controlSize(.mini)
                    .tint(Theme.work)
                    .frame(width: 96)

                Text("\(Int((manager.isMuted ? 0 : manager.volume) * 100))%")
                    .font(.system(size: 9.5, weight: .medium))
                    .foregroundStyle(Theme.textTertiary)
                    .monospacedDigit()
                    .frame(width: 30, alignment: .leading)

                Spacer(minLength: 0)

                Text("开始午休自动播放")
                    .font(.system(size: 9.5))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.divineCard)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Theme.work.opacity(0.22), lineWidth: 0.8)
        }
    }

    // MARK: - 右下：4 阶段引导进度卡

    private var stagesCard: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("NSDR 4 阶段引导")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundStyle(Color.primary)
                Spacer(minLength: 4)
                Text("随 20 分钟音频自动推进")
                    .font(.system(size: 9.5))
                    .foregroundStyle(Theme.textTertiary)
            }

            VStack(spacing: 5) {
                ForEach(Array(LunchNapManager.stages.enumerated()), id: \.element.id) { idx, stage in
                    let isDone = manager.state == .completed || (manager.isActive && idx < manager.currentStageIndex)
                    let isCurrent = manager.isActive && idx == manager.currentStageIndex
                    let isPreviewSelected = !manager.isActive && idx == displayedStageIndex
                    let showDetail = isCurrent || isPreviewSelected

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .center, spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(
                                        isDone
                                            ? Theme.jieqi.opacity(0.18)
                                            : ((isCurrent || isPreviewSelected) ? Theme.work : Theme.work.opacity(0.14))
                                    )
                                if isDone {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 8.5, weight: .bold))
                                        .foregroundStyle(Theme.jieqi)
                                } else {
                                    Text("\(stage.id)")
                                        .font(.system(size: 9, weight: .bold, design: .rounded))
                                        .foregroundStyle((isCurrent || isPreviewSelected) ? Color.white : Theme.work)
                                }
                            }
                            .frame(width: 17, height: 17)

                            Text(stage.title)
                                .font(.system(size: 11, weight: (isCurrent || isPreviewSelected) ? .bold : .semibold))
                                .foregroundStyle(isDone ? Theme.textTertiary : Color.primary)
                                .strikethrough(isDone, color: Theme.textTertiary)
                                .lineLimit(1)

                            Spacer(minLength: 4)

                            Text(isCurrent ? "还剩 \(manager.formattedStageRemaining)" : stage.durationLabel)
                                .font(.system(size: 9.5, weight: (isCurrent || isPreviewSelected) ? .semibold : .medium))
                                .foregroundStyle((isCurrent || isPreviewSelected) ? Theme.work : Theme.textTertiary)
                                .monospacedDigit()
                        }

                        if showDetail {
                            Text(stage.instruction)
                                .font(.system(size: 10))
                                .foregroundStyle(Theme.textSecondary)
                                .lineSpacing(1.5)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.leading, 25)
                        }

                        if isCurrent {
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule(style: .continuous)
                                        .fill(Theme.work.opacity(0.16))
                                    Capsule(style: .continuous)
                                        .fill(Theme.work)
                                        .frame(width: max(4, geo.size.width * manager.currentStageProgress))
                                        .animation(.linear(duration: 0.35), value: manager.currentStageProgress)
                                }
                            }
                            .frame(height: 3)
                            .padding(.leading, 25)
                        }
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, showDetail ? 6.5 : 5.5)
                    .background {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill((isCurrent || isPreviewSelected) ? Theme.work.opacity(0.10) : Theme.divineInset)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(
                                (isCurrent || isPreviewSelected) ? Theme.work.opacity(0.32) : Color.clear,
                                lineWidth: 0.9
                            )
                    }
                    .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .onTapGesture {
                        if !manager.isActive {
                            previewStageIndex = idx
                        }
                    }
                    .pointerCursor()
                }
            }
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.divineCard)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Theme.divineCardStroke, lineWidth: 0.8)
        }
    }

    // MARK: - 底部单行每日午休提醒条

    private var reminderBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 5) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Theme.work)
                Text("每日午休提醒")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(Color.primary)
            }

            HStack(spacing: 4) {
                ForEach(reminderPresets, id: \.label) { preset in
                    let selected = manager.reminderHour == preset.hour && manager.reminderMinute == preset.minute
                    Button {
                        manager.reminderHour = preset.hour
                        manager.reminderMinute = preset.minute
                        manager.reminderEnabled = true
                    } label: {
                        Text(preset.label)
                            .font(.system(size: 10.5, weight: selected ? .semibold : .medium))
                            .monospacedDigit()
                            .foregroundStyle(selected ? Theme.work : Theme.textSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3.5)
                            .background {
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(selected ? Theme.work.opacity(0.14) : Theme.innerFill)
                            }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                }
            }

            Text(
                manager.reminderEnabled
                    ? "每天 \(manager.formattedReminderTime) 弹出提醒（投屏自动静默）"
                    : "开启后到点自动弹窗提醒午休"
            )
            .font(.system(size: 10))
            .foregroundStyle(Theme.textTertiary)
            .lineLimit(1)

            Spacer(minLength: 4)

            Toggle("", isOn: $manager.reminderEnabled)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(Theme.divineCard)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(Theme.divineCardStroke, lineWidth: 0.8)
        }
    }
}
