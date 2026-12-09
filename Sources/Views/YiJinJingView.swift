import AppKit
import SwiftUI

/// 「易筋经十二式」独立引导主界面：东方静谧画册风（左侧全幅竖屏动图/3D画框，右侧留白排版与十二式目录）
struct YiJinJingView: View {
    @Bindable var manager: YiJinJingManager
    @State private var hoveredPostureID: Int?

    static let defaultWidth: CGFloat = 900
    static let defaultHeight: CGFloat = 556

    private let gridColumns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    /// 一纸精工色板（遵循 DESIGN.md：温润宣纸 #F7F5F0 / 阳极碳墨 #141416 + 朱砂印）
    private enum Palette {
        static let canvas = Theme.dynamic(
            light: Theme.rgb(247, 245, 240),
            dark: Theme.rgb(20, 20, 22)
        )
        static let panel = Theme.dynamic(
            light: Theme.rgb(253, 251, 247),
            dark: Theme.rgb(28, 28, 32)
        )
        static let tileIdle = Theme.dynamic(
            light: Theme.rgb(237, 234, 227),
            dark: Theme.rgb(31, 31, 35)
        )
        static let ink = Theme.dynamic(
            light: Theme.rgb(28, 26, 24),
            dark: Theme.rgb(242, 239, 233)
        )
        static let inkOnActive = Theme.dynamic(
            light: Theme.rgb(247, 245, 240),
            dark: Theme.rgb(20, 20, 22)
        )
        static let inkSecondary = Theme.dynamic(
            light: Theme.rgb(94, 90, 84),
            dark: Theme.rgb(162, 158, 150)
        )
        static let inkMuted = Theme.dynamic(
            light: Theme.rgb(150, 145, 136),
            dark: Theme.rgb(107, 104, 98)
        )
        static let seal = Theme.dynamic(
            light: Theme.rgb(184, 59, 36),
            dark: Theme.rgb(217, 91, 61)
        )
        static let sealOnActive = Theme.dynamic(
            light: Theme.rgb(217, 91, 61),
            dark: Theme.rgb(184, 59, 36)
        )
        static let sage = Theme.dynamic(
            light: Theme.rgb(94, 90, 84),
            dark: Theme.rgb(162, 158, 150)
        )
        static let hairline = Theme.dynamic(
            light: NSColor(srgbRed: 28/255, green: 26/255, blue: 24/255, alpha: 0.10),
            dark: NSColor(srgbRed: 242/255, green: 239/255, blue: 233/255, alpha: 0.10)
        )
        static let hairlineStrong = Theme.dynamic(
            light: NSColor(srgbRed: 28/255, green: 26/255, blue: 24/255, alpha: 0.17),
            dark: NSColor(srgbRed: 242/255, green: 239/255, blue: 233/255, alpha: 0.17)
        )
    }

    var body: some View {
        HStack(spacing: 0) {
            // 左栏：全幅沉浸式竖屏画布（含顶部安全区与右下悬浮模式切换）
            visualStage
                .frame(width: 364, height: 556)

            Rectangle()
                .fill(Palette.hairline)
                .frame(width: 0.8)

            // 右栏：宣纸跟练台
            VStack(alignment: .leading, spacing: 0) {
                topUtilityBar
                    .padding(.bottom, 10)

                Rectangle()
                    .fill(Palette.hairline)
                    .frame(height: 0.8)
                    .padding(.bottom, 14)

                heroPostureSection
                    .padding(.bottom, 14)

                transportModule

                Spacer(minLength: 8)

                posturesIndexSection
            }
            .padding(.horizontal, 28)
            .padding(.top, 18)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(width: Self.defaultWidth, height: Self.defaultHeight, alignment: .topLeading)
        .background(Palette.canvas)
        .focusEffectDisabled()
    }

    // MARK: - 左侧全幅沉浸式视觉舞台

    private var visualStage: some View {
        let posture = manager.currentPosture
        let gifURL = YiJinJingManager.gifURL(for: posture.modelID)
        let photo = gifURL == nil ? YiJinJingManager.photoImage(for: posture.modelID) : nil
        let showsPhotoMedia = manager.visualMode == .photo && (gifURL != nil || photo != nil)

        return ZStack(alignment: .topTrailing) {
            if showsPhotoMedia {
                ZStack(alignment: .bottomLeading) {
                    if let gifURL {
                        AnimatedGIFView(url: gifURL)
                            .frame(width: 364, height: 556)
                    } else if let nsImage = photo {
                        Image(nsImage: nsImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 364, height: 556)
                    }

                    // 顶部轻柔暗渐层：保证左上角红黄绿交通灯按钮在浅色墙面上依然清晰
                    VStack(spacing: 0) {
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.16),
                                Color.black.opacity(0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 48)
                        Spacer()
                    }
                    .allowsHitTesting(false)

                    // 底部三段式柔暗渐层，人物主体 100% 无遮挡
                    LinearGradient(
                        stops: [
                            .init(color: Color.black.opacity(0), location: 0),
                            .init(color: Color.black.opacity(0.20), location: 0.45),
                            .init(color: Color.black.opacity(0.60), location: 1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 92)
                    .allowsHitTesting(false)

                    HStack(spacing: 7) {
                        Circle()
                            .fill(Theme.accentBright)
                            .frame(width: 5.5, height: 5.5)
                        Text(posture.visualCue)
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.95))
                            .lineLimit(1)
                            .shadow(color: .black.opacity(0.28), radius: 2, y: 1)

                        Spacer(minLength: 6)

                        Text("\(posture.indexLabel) / 12")
                            .font(.system(size: 10.5, weight: .medium, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(Color.white.opacity(0.72))
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 16)
                    .allowsHitTesting(false)
                }
                .frame(width: 364, height: 556)
                .clipped()
            } else {
                ZStack {
                    Palette.tileIdle.opacity(0.45)

                    Rest3DSceneView(
                        modelID: posture.modelID,
                        tint: Palette.seal,
                        icon: "figure.martial.arts",
                        visualCue: posture.visualCue,
                        height: 496,
                        fitFactor: 2.05
                    )
                    .padding(.top, 44)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 16)
                }
                .frame(width: 364, height: 556)
            }

            // 右上角悬浮毛玻璃「实拍 / 3D」切换胶囊
            HStack(spacing: 2) {
                ForEach(YiJinJingVisualMode.allCases) { mode in
                    let selected = manager.visualMode == mode
                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) {
                            manager.visualMode = mode
                        }
                    } label: {
                        Text(mode == .photo ? "实拍" : "3D")
                            .font(.system(size: 10.5, weight: selected ? .semibold : .medium))
                            .foregroundStyle(
                                selected
                                    ? Color(nsColor: Theme.rgb(28, 26, 24))
                                    : Color.white.opacity(0.84)
                            )
                            .padding(.horizontal, 9.5)
                            .frame(height: 22)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(selected ? Color.white.opacity(0.94) : Color.clear)
                                    .shadow(color: selected ? .black.opacity(0.10) : .clear, radius: 1.5, y: 0.5)
                            }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                }
            }
            .padding(2.5)
            .background {
                ZStack {
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)
                    Capsule(style: .continuous)
                        .fill(Color.black.opacity(0.16))
                }
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(Color.white.opacity(0.24), lineWidth: 0.6)
            }
            .padding(.top, 14)
            .padding(.trailing, 14)
        }
        .frame(width: 364, height: 556)
    }

    // MARK: - 右上：极简工具条（品牌眉标 + 时长 + 语音）

    private var topUtilityBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(Palette.seal)
                    .frame(width: 2.5, height: 12)

                Text("易筋经")
                    .font(.system(size: 13, weight: .semibold, design: .serif))
                    .foregroundStyle(Palette.ink)
                    .tracking(0.8)

                Text("十二式")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(Palette.inkMuted)

                if manager.completedTodayCount > 0 {
                    Text("今日 \(manager.completedTodayCount) 遍")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Palette.seal)
                        .padding(.horizontal, 6.5)
                        .padding(.vertical, 2.5)
                        .background {
                            Capsule(style: .continuous)
                                .fill(Palette.seal.opacity(0.12))
                        }
                }
            }

            Spacer(minLength: 4)

            // 每式时长：30s / 60s / 90s
            HStack(spacing: 2) {
                ForEach(YiJinJingManager.durationOptions, id: \.self) { sec in
                    let selected = manager.secondsPerPosture == sec
                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) {
                            manager.secondsPerPosture = sec
                        }
                    } label: {
                        Text("\(sec)s")
                            .font(.system(size: 10.5, weight: selected ? .semibold : .medium))
                            .monospacedDigit()
                            .foregroundStyle(selected ? Palette.ink : Palette.inkMuted)
                            .padding(.horizontal, 7.5)
                            .frame(height: 22)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(selected ? Palette.panel : Color.clear)
                                    .shadow(color: selected ? .black.opacity(0.06) : .clear, radius: 1.5, y: 0.5)
                            }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                }
            }
            .padding(2)
            .frame(height: 26)
            .background {
                Capsule(style: .continuous)
                    .fill(Palette.tileIdle.opacity(0.85))
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(Palette.hairline, lineWidth: 0.6)
            }

            // 语音口令图标按钮
            Button {
                manager.voiceGuideEnabled.toggle()
            } label: {
                Image(systemName: manager.voiceGuideEnabled ? "speaker.wave.2.fill" : "speaker.slash")
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(manager.voiceGuideEnabled ? Palette.ink : Palette.inkMuted)
                    .frame(width: 28, height: 26)
                    .background {
                        Capsule(style: .continuous)
                            .fill(manager.voiceGuideEnabled ? Palette.panel : Palette.tileIdle.opacity(0.85))
                    }
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(Palette.hairline, lineWidth: 0.6)
                    }
            }
            .buttonStyle(.plain)
            .pointerCursor()
            .help(manager.voiceGuideEnabled ? "换式时语音播报口令（点击关闭）" : "已静音口令（点击开启）")
        }
    }

    // MARK: - 当前招式主标题与要领

    private var heroPostureSection: some View {
        let posture = manager.currentPosture
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text("第 \(posture.indexLabel) 式")
                    .font(.system(size: 10.5, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Palette.seal)
                    .padding(.horizontal, 7.5)
                    .padding(.vertical, 2.5)
                    .background {
                        Capsule(style: .continuous)
                            .fill(Palette.seal.opacity(0.11))
                    }

                Text(posture.benefit)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(Palette.inkSecondary)
            }

            Text(posture.name)
                .font(.system(size: 26, weight: .semibold, design: .serif))
                .foregroundStyle(Palette.ink)
                .tracking(-0.3)
                .lineLimit(1)

            Text(posture.instruction)
                .font(.system(size: 12))
                .foregroundStyle(Palette.inkSecondary)
                .lineSpacing(3.8)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 40, alignment: .topLeading)
        }
    }

    // MARK: - 环形倒计时与呼吸中控台

    private var transportModule: some View {
        let posture = manager.currentPosture
        let canGoNext = manager.currentIndex < YiJinJingManager.postures.count - 1 || manager.isActive
        let isPrimaryHighlighted = manager.state != .running

        return HStack(spacing: 14) {
            // 左侧 60×60 环形倒计时表盘
            ZStack {
                if manager.isRunning {
                    Circle()
                        .stroke((manager.isInhaling ? Palette.seal : Palette.sage).opacity(0.24), lineWidth: 2)
                        .padding(-4)
                }

                Circle()
                    .stroke(Palette.hairlineStrong, lineWidth: 3.5)

                Circle()
                    .trim(from: 0, to: manager.postureProgress)
                    .stroke(
                        manager.state == .completed ? Palette.sage : Palette.seal,
                        style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.35), value: manager.postureProgress)

                if manager.state == .completed {
                    Image(systemName: "checkmark")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Palette.sage)
                } else {
                    Text(manager.formattedPostureRemaining)
                        .font(.system(size: 15.5, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                        .contentTransition(.numericText())
                }
            }
            .frame(width: 60, height: 60)

            // 右侧双行交互区：呼吸引导条 + 播控按钮行
            VStack(alignment: .leading, spacing: 10) {
                // 上行：呼吸引导条
                HStack(spacing: 6) {
                    if manager.state == .completed {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.sage)
                        Text("功德圆满 · 双手叠丹田静息")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                    } else if manager.isRunning {
                        Text(manager.breathPhaseLabel)
                            .font(.system(size: 10, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 6.5)
                            .padding(.vertical, 2)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(manager.isInhaling ? Palette.seal : Palette.sage)
                            }
                        Text(posture.breathCue)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                    } else {
                        Circle()
                            .fill(Palette.sage)
                            .frame(width: 5.5, height: 5.5)
                        Text(posture.breathCue)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        Text("空格跟练")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(Palette.inkMuted)
                    }
                }

                // 下行：播控按钮行
                HStack(spacing: 7) {
                    Button {
                        manager.toggleStartPause()
                    } label: {
                        HStack(spacing: 5.5) {
                            Image(systemName: primaryButtonIcon)
                                .font(.system(size: 10, weight: .bold))
                            Text(primaryButtonTitle)
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundStyle(isPrimaryHighlighted ? Color.white : Palette.inkOnActive)
                        .padding(.horizontal, 16)
                        .frame(height: 32)
                        .background {
                            Capsule(style: .continuous)
                                .fill(isPrimaryHighlighted ? Palette.seal : Palette.ink)
                        }
                        .shadow(color: (isPrimaryHighlighted ? Palette.seal : Color.black).opacity(0.18), radius: 4, y: 2)
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                    .keyboardShortcut(.space, modifiers: [])

                    Button {
                        manager.previousPosture()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(manager.currentIndex > 0 ? Palette.ink : Palette.inkMuted.opacity(0.45))
                            .frame(width: 32, height: 32)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(Palette.tileIdle)
                            }
                    }
                    .buttonStyle(.plain)
                    .disabled(manager.currentIndex == 0)
                    .pointerCursor()
                    .keyboardShortcut(.leftArrow, modifiers: [])
                    .help("上一式")

                    Button {
                        manager.nextPosture()
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(canGoNext ? Palette.ink : Palette.inkMuted.opacity(0.45))
                            .frame(width: 32, height: 32)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(Palette.tileIdle)
                            }
                    }
                    .buttonStyle(.plain)
                    .disabled(!canGoNext)
                    .pointerCursor()
                    .keyboardShortcut(.rightArrow, modifiers: [])
                    .help(
                        manager.currentIndex == YiJinJingManager.postures.count - 1
                            ? (manager.isActive ? "完成收功" : "已是最后一式")
                            : "下一式"
                    )

                    if manager.isActive || manager.state == .completed {
                        Button {
                            manager.resetPractice()
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 10.5, weight: .semibold))
                                .foregroundStyle(Palette.inkSecondary)
                                .frame(width: 32, height: 32)
                                .background {
                                    Capsule(style: .continuous)
                                        .fill(Palette.tileIdle)
                                }
                        }
                        .buttonStyle(.plain)
                        .pointerCursor()
                        .help("重置练习")
                    }

                    Spacer(minLength: 4)

                    Text(manager.isActive ? "剩余 \(manager.formattedTotalRemaining)" : "共 \(manager.totalMinutesLabel)")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(manager.isActive ? Palette.seal : Palette.inkMuted)
                        .monospacedDigit()
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(Palette.panel)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(Palette.hairline, lineWidth: 0.8)
        }
        .shadow(color: Color.black.opacity(0.05), radius: 12, x: 0, y: 4)
    }

    private var primaryButtonIcon: String {
        switch manager.state {
        case .idle: return "play.fill"
        case .running: return "pause.fill"
        case .paused: return "play.fill"
        case .completed: return "arrow.clockwise"
        }
    }

    private var primaryButtonTitle: String {
        switch manager.state {
        case .idle: return "开始跟练"
        case .running: return "暂停"
        case .paused: return "继续"
        case .completed: return "再练一遍"
        }
    }

    // MARK: - 十二式进度段条 + 精炼目录

    private var posturesIndexSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("十二式目录")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.inkMuted)
                    .tracking(0.5)
                Spacer(minLength: 4)
                Text(
                    manager.isActive
                        ? "已完成 \(manager.completedPostureIDs.count) / \(YiJinJingManager.postures.count)"
                        : "点击任意一式切换预览"
                )
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(manager.isActive ? Palette.seal : Palette.inkMuted)
                .monospacedDigit()
            }

            // 十二段微进度条
            HStack(spacing: 4) {
                ForEach(Array(YiJinJingManager.postures.enumerated()), id: \.element.id) { idx, posture in
                    let isSelected = manager.currentIndex == idx
                    let isDone = manager.completedPostureIDs.contains(posture.id)
                    Capsule(style: .continuous)
                        .fill(
                            isSelected
                                ? Palette.seal
                                : (isDone ? Palette.sage : Palette.hairlineStrong)
                        )
                        .frame(height: 3.5)
                }
            }

            LazyVGrid(columns: gridColumns, spacing: 8) {
                ForEach(Array(YiJinJingManager.postures.enumerated()), id: \.element.id) { idx, posture in
                    postureTile(posture, index: idx)
                }
            }
        }
    }

    private func postureTile(_ posture: YiJinJingPosture, index: Int) -> some View {
        let isSelected = manager.currentIndex == index
        let isDone = manager.completedPostureIDs.contains(posture.id)
        let isHovered = hoveredPostureID == posture.id

        return Button {
            withAnimation(.easeInOut(duration: 0.14)) {
                manager.selectPosture(at: index)
            }
        } label: {
            HStack(spacing: 8) {
                if isDone && !isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Palette.sage)
                        .frame(width: 16, alignment: .center)
                } else {
                    Text(posture.indexLabel)
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(isSelected ? Palette.sealOnActive : Palette.inkMuted)
                        .frame(width: 16, alignment: .leading)
                }

                Text(posture.shortName)
                    .font(.system(size: 12, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? Palette.inkOnActive : Palette.ink)
                    .lineLimit(1)

                Spacer(minLength: 0)

                if isSelected && manager.isRunning {
                    Circle()
                        .fill(Palette.sealOnActive)
                        .frame(width: 5, height: 5)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 36)
            .background {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(
                        isSelected
                            ? Palette.ink
                            : (isDone
                                ? Palette.sage.opacity(0.09)
                                : (isHovered ? Palette.panel : Palette.panel.opacity(0.75)))
                    )
            }
            .overlay {
                if !isSelected {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(
                            isDone
                                ? Palette.sage.opacity(0.30)
                                : (isHovered ? Palette.hairlineStrong : Palette.hairline),
                            lineWidth: 0.75
                        )
                }
            }
            .shadow(color: isSelected ? Color.black.opacity(0.10) : .clear, radius: 4, y: 1.5)
            .contentShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .buttonStyle(.plain)
        .pointerCursor()
        .onHover { hovering in
            hoveredPostureID = hovering ? posture.id : (hoveredPostureID == posture.id ? nil : hoveredPostureID)
        }
    }
}

/// 原生循环播放 GIF 动图视图（Aspect Fill 铺满且在定时刷新时不重置动画帧）
private struct AnimatedGIFView: NSViewRepresentable {
    let url: URL

    final class Coordinator {
        var currentURL: URL?
    }

    final class AspectFillContainer: NSView {
        let imageView: NSImageView = {
            let iv = NSImageView()
            iv.animates = false
            iv.imageScaling = .scaleProportionallyUpOrDown
            iv.imageFrameStyle = .none
            iv.isEditable = false
            iv.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            iv.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
            return iv
        }()

        private var visibilityObservers: [NSObjectProtocol] = []

        override init(frame frameRect: NSRect) {
            super.init(frame: frameRect)
            wantsLayer = true
            layer?.masksToBounds = true
            addSubview(imageView)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        deinit {
            for observer in visibilityObservers {
                NotificationCenter.default.removeObserver(observer)
            }
            visibilityObservers.removeAll()
            imageView.animates = false
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            for observer in visibilityObservers {
                NotificationCenter.default.removeObserver(observer)
            }
            visibilityObservers.removeAll()

            guard let window else {
                imageView.animates = false
                return
            }

            let center = NotificationCenter.default
            visibilityObservers.append(
                center.addObserver(
                    forName: NSWindow.didChangeOcclusionStateNotification,
                    object: window,
                    queue: .main
                ) { [weak self] _ in
                    self?.syncAnimationWithVisibility()
                }
            )
            visibilityObservers.append(
                center.addObserver(
                    forName: NSWindow.didDeminiaturizeNotification,
                    object: window,
                    queue: .main
                ) { [weak self] _ in
                    self?.syncAnimationWithVisibility()
                }
            )
            visibilityObservers.append(
                center.addObserver(
                    forName: NSWindow.didMiniaturizeNotification,
                    object: window,
                    queue: .main
                ) { [weak self] _ in
                    self?.imageView.animates = false
                }
            )
            visibilityObservers.append(
                center.addObserver(
                    forName: NSWindow.willCloseNotification,
                    object: window,
                    queue: .main
                ) { [weak self] _ in
                    self?.imageView.animates = false
                }
            )

            syncAnimationWithVisibility()
        }

        override func viewDidHide() {
            super.viewDidHide()
            imageView.animates = false
        }

        override func viewDidUnhide() {
            super.viewDidUnhide()
            syncAnimationWithVisibility()
        }

        func syncAnimationWithVisibility() {
            let shouldAnimate = !isHiddenOrHasHiddenAncestor
                && (window?.isVisible == true)
                && (window?.occlusionState.contains(.visible) == true)
            if imageView.animates != shouldAnimate {
                imageView.animates = shouldAnimate
            }
        }

        override func layout() {
            super.layout()
            updateImageViewFrame()
        }

        func updateImageViewFrame() {
            guard bounds.width > 0, bounds.height > 0 else { return }
            guard let imgSize = imageView.image?.size, imgSize.width > 0, imgSize.height > 0 else {
                imageView.frame = bounds
                return
            }
            let scale = max(bounds.width / imgSize.width, bounds.height / imgSize.height)
            let drawW = imgSize.width * scale
            let drawH = imgSize.height * scale
            let drawX = (bounds.width - drawW) / 2
            let drawY = (bounds.height - drawH) / 2
            imageView.frame = NSRect(x: drawX, y: drawY, width: drawW, height: drawH)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> AspectFillContainer {
        let container = AspectFillContainer()
        loadGIF(into: container, coordinator: context.coordinator)
        return container
    }

    func updateNSView(_ nsView: AspectFillContainer, context: Context) {
        if context.coordinator.currentURL != url {
            loadGIF(into: nsView, coordinator: context.coordinator)
        } else {
            nsView.syncAnimationWithVisibility()
        }
    }

    static func dismantleNSView(_ nsView: AspectFillContainer, coordinator: Coordinator) {
        nsView.imageView.animates = false
    }

    private func loadGIF(into container: AspectFillContainer, coordinator: Coordinator) {
        coordinator.currentURL = url
        container.imageView.animates = false
        container.imageView.image = NSImage(contentsOf: url)
        container.syncAnimationWithVisibility()
        container.updateImageViewFrame()
    }
}
