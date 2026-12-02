import AppKit
import SwiftUI

/// 「易筋经十二式」独立引导主界面：东方静谧画册风（左侧全幅竖屏动图/3D画框，右侧留白排版与十二式目录）
struct YiJinJingView: View {
    @Bindable var manager: YiJinJingManager

    static let defaultWidth: CGFloat = 900
    static let defaultHeight: CGFloat = 556

    private let gridColumns = [
        GridItem(.flexible(), spacing: 9),
        GridItem(.flexible(), spacing: 9),
        GridItem(.flexible(), spacing: 9)
    ]

    /// 东方静谧色板：暖宣纸 × 墨炭 × 朱砂印 × 淡竹青（与阳光亚麻实拍棚色调统一）
    private enum Palette {
        static let canvas = Theme.dynamic(
            light: Theme.rgb(246, 243, 236),
            dark: Theme.rgb(24, 23, 21)
        )
        static let panel = Theme.dynamic(
            light: Theme.rgb(252, 250, 246),
            dark: Theme.rgb(34, 32, 29)
        )
        static let tileIdle = Theme.dynamic(
            light: Theme.rgb(236, 231, 222),
            dark: Theme.rgb(44, 41, 37)
        )
        static let ink = Theme.dynamic(
            light: Theme.rgb(31, 29, 26),
            dark: Theme.rgb(242, 238, 230)
        )
        static let inkOnActive = Theme.dynamic(
            light: Theme.rgb(250, 248, 243),
            dark: Theme.rgb(24, 23, 21)
        )
        static let inkSecondary = Theme.dynamic(
            light: Theme.rgb(96, 90, 82),
            dark: Theme.rgb(178, 172, 162)
        )
        static let inkMuted = Theme.dynamic(
            light: Theme.rgb(144, 137, 126),
            dark: Theme.rgb(126, 120, 111)
        )
        static let seal = Theme.dynamic(
            light: Theme.rgb(181, 75, 52),
            dark: Theme.rgb(220, 116, 92)
        )
        static let sage = Theme.dynamic(
            light: Theme.rgb(88, 116, 86),
            dark: Theme.rgb(138, 174, 134)
        )
        static let hairline = Theme.dynamic(
            light: NSColor(srgbRed: 0.16, green: 0.14, blue: 0.11, alpha: 0.09),
            dark: NSColor(srgbRed: 0.94, green: 0.91, blue: 0.85, alpha: 0.11)
        )
    }

    var body: some View {
        HStack(alignment: .top, spacing: 28) {
            // 左栏：纯净全幅竖屏人物画框（零悬浮遮挡）
            visualStage
                .frame(width: 344, height: 508)

            // 右栏：无嵌套卡片的呼吸感排版
            VStack(alignment: .leading, spacing: 0) {
                topUtilityBar
                    .padding(.bottom, 14)

                Rectangle()
                    .fill(Palette.hairline)
                    .frame(height: 0.8)
                    .padding(.bottom, 20)

                heroPostureSection
                    .padding(.bottom, 18)

                transportModule
                    .padding(.bottom, 22)

                Spacer(minLength: 0)

                posturesIndexSection
            }
            .frame(maxWidth: .infinity, minHeight: 508, maxHeight: 508, alignment: .topLeading)
        }
        .padding(24)
        .frame(width: Self.defaultWidth, height: Self.defaultHeight, alignment: .topLeading)
        .background(Palette.canvas)
    }

    // MARK: - 左侧全幅竖屏画框

    @ViewBuilder
    private var visualStage: some View {
        let posture = manager.currentPosture
        let gifURL = YiJinJingManager.gifURL(for: posture.modelID)
        let photo = gifURL == nil ? YiJinJingManager.photoImage(for: posture.modelID) : nil
        let showsPhotoMedia = manager.visualMode == .photo && (gifURL != nil || photo != nil)

        if showsPhotoMedia {
            ZStack(alignment: .bottomLeading) {
                if let gifURL {
                    AnimatedGIFView(url: gifURL)
                        .frame(width: 344, height: 508)
                } else if let nsImage = photo {
                    Image(nsImage: nsImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 344, height: 508)
                }

                // 仅覆盖底部木地板边缘的柔暗渐层，人物主体 100% 无遮挡
                LinearGradient(
                    colors: [
                        Color.black.opacity(0),
                        Color.black.opacity(0.46)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 68)
                .allowsHitTesting(false)

                HStack(spacing: 7) {
                    Circle()
                        .fill(Palette.seal)
                        .frame(width: 5.5, height: 5.5)
                    Text(posture.visualCue)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.94))
                        .lineLimit(1)
                        .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 14)
                .allowsHitTesting(false)
            }
            .frame(width: 344, height: 508)
            .background(Palette.tileIdle)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Palette.hairline, lineWidth: 0.8)
            }
            .shadow(color: Color.black.opacity(0.07), radius: 12, x: 0, y: 5)
        } else {
            Rest3DSceneView(
                modelID: posture.modelID,
                tint: Palette.seal,
                icon: "figure.martial.arts",
                visualCue: posture.visualCue,
                height: 508,
                fitFactor: 2.05
            )
            .frame(width: 344, height: 508)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
        }
    }

    // MARK: - 右上：极简工具条（标题 + 动图/3D切换 + 时长 + 语音）

    private var topUtilityBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Text("易筋经 · 十二式")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.inkSecondary)
                    .tracking(0.6)

                if manager.completedTodayCount > 0 {
                    Text("今日 \(manager.completedTodayCount) 遍")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Palette.seal)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background {
                            Capsule(style: .continuous)
                                .fill(Palette.seal.opacity(0.12))
                        }
                }
            }

            Spacer(minLength: 4)

            // 动图 / 3D 分段开关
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
                            .foregroundStyle(selected ? Palette.ink : Palette.inkMuted)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3.5)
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
            .background {
                Capsule(style: .continuous)
                    .fill(Palette.tileIdle)
            }

            // 每式时长：30s / 60s / 90s
            HStack(spacing: 2) {
                ForEach(YiJinJingManager.durationOptions, id: \.self) { sec in
                    let selected = manager.secondsPerPosture == sec
                    Button {
                        manager.secondsPerPosture = sec
                    } label: {
                        Text("\(sec)s")
                            .font(.system(size: 10.5, weight: selected ? .semibold : .medium))
                            .monospacedDigit()
                            .foregroundStyle(selected ? Palette.ink : Palette.inkMuted)
                            .padding(.horizontal, 6.5)
                            .padding(.vertical, 3.5)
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
            .background {
                Capsule(style: .continuous)
                    .fill(Palette.tileIdle)
            }

            // 语音口令图标按钮
            Button {
                manager.voiceGuideEnabled.toggle()
            } label: {
                Image(systemName: manager.voiceGuideEnabled ? "speaker.wave.2.fill" : "speaker.slash")
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(manager.voiceGuideEnabled ? Palette.ink : Palette.inkMuted)
                    .frame(width: 26, height: 24)
                    .background {
                        Capsule(style: .continuous)
                            .fill(Palette.tileIdle)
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
            HStack(spacing: 6) {
                Text("第 \(posture.indexLabel) 式")
                    .font(.system(size: 11, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Palette.seal)

                Text("·")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Palette.inkMuted)

                Text(posture.benefit)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.inkMuted)
            }

            Text(posture.name)
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)

            Text(posture.instruction)
                .font(.system(size: 12))
                .foregroundStyle(Palette.inkSecondary)
                .lineSpacing(3.5)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 54, alignment: .topLeading)
                .padding(.top, 2)
        }
    }

    // MARK: - 计时、呼吸节拍与播放控制条

    private var transportModule: some View {
        let posture = manager.currentPosture
        return VStack(spacing: 10) {
            HStack(spacing: 12) {
                // 大号等宽计时 + 呼吸节拍
                VStack(alignment: .leading, spacing: 2) {
                    if manager.state == .completed {
                        HStack(spacing: 5) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 15))
                                .foregroundStyle(Palette.sage)
                            Text("功德圆满")
                                .font(.system(size: 17, weight: .semibold, design: .serif))
                                .foregroundStyle(Palette.ink)
                        }
                    } else {
                        Text(manager.formattedPostureRemaining)
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(Palette.ink)
                            .contentTransition(.numericText())
                    }

                    HStack(spacing: 5) {
                        Circle()
                            .fill(manager.isRunning ? (manager.isInhaling ? Palette.seal : Palette.sage) : Palette.inkMuted.opacity(0.5))
                            .frame(width: 5, height: 5)
                        Text(manager.isRunning ? "\(manager.breathPhaseLabel) · \(posture.breathCue)" : posture.breathCue)
                            .font(.system(size: 10.5, weight: manager.isRunning ? .semibold : .regular))
                            .foregroundStyle(manager.isRunning ? Palette.ink : Palette.inkMuted)
                            .monospacedDigit()
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 4)

                // 控制按钮组：上一式 / 主按钮 / 下一式 / 重置
                HStack(spacing: 6) {
                    Button {
                        manager.previousPosture()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(manager.currentIndex > 0 ? Palette.ink : Palette.inkMuted.opacity(0.45))
                            .frame(width: 32, height: 34)
                            .background {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(Palette.tileIdle)
                            }
                    }
                    .buttonStyle(.plain)
                    .disabled(manager.currentIndex == 0)
                    .pointerCursor()
                    .help("上一式")

                    Button {
                        manager.toggleStartPause()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: primaryButtonIcon)
                                .font(.system(size: 10.5, weight: .bold))
                            Text(primaryButtonTitle)
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundStyle(Palette.inkOnActive)
                        .padding(.horizontal, 16)
                        .frame(height: 34)
                        .background {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(Palette.ink)
                        }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()

                    Button {
                        manager.nextPosture()
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                            .frame(width: 32, height: 34)
                            .background {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(Palette.tileIdle)
                            }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                    .help(manager.currentIndex == YiJinJingManager.postures.count - 1 ? "完成收功" : "下一式")

                    if manager.isActive || manager.state == .completed {
                        Button {
                            manager.resetPractice()
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Palette.inkSecondary)
                                .frame(width: 32, height: 34)
                                .background {
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .fill(Palette.tileIdle)
                                }
                        }
                        .buttonStyle(.plain)
                        .pointerCursor()
                        .help("重置练习")
                    }
                }
            }

            // 极细朱砂进度条
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(Palette.tileIdle)
                    Capsule(style: .continuous)
                        .fill(Palette.seal)
                        .frame(width: max(0, geo.size.width * manager.postureProgress))
                        .animation(.linear(duration: 0.35), value: manager.postureProgress)
                }
            }
            .frame(height: 2.5)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Palette.panel)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Palette.hairline, lineWidth: 0.8)
        }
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

    // MARK: - 十二式极简目录（直接平铺于宣纸底面）

    private var posturesIndexSection: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                Text("十二式目录")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.inkMuted)
                    .tracking(0.5)
                Spacer(minLength: 4)
                Text(manager.isActive ? "总剩余 \(manager.formattedTotalRemaining)" : "全套 12 式 · \(manager.totalMinutesLabel)")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(manager.isActive ? Palette.seal : Palette.inkMuted)
                    .monospacedDigit()
            }

            LazyVGrid(columns: gridColumns, spacing: 9) {
                ForEach(Array(YiJinJingManager.postures.enumerated()), id: \.element.id) { idx, posture in
                    postureTile(posture, index: idx)
                }
            }
        }
    }

    private func postureTile(_ posture: YiJinJingPosture, index: Int) -> some View {
        let isSelected = manager.currentIndex == index
        let isDone = manager.completedPostureIDs.contains(posture.id)

        return Button {
            manager.selectPosture(at: index)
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
                        .foregroundStyle(isSelected ? Palette.seal : Palette.inkMuted)
                        .frame(width: 16, alignment: .leading)
                }

                Text(posture.shortName)
                    .font(.system(size: 12, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? Palette.inkOnActive : Palette.ink)
                    .lineLimit(1)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background {
                RoundedRectangle(cornerRadius: 9.5, style: .continuous)
                    .fill(isSelected ? Palette.ink : Palette.tileIdle.opacity(0.68))
            }
            .contentShape(RoundedRectangle(cornerRadius: 9.5, style: .continuous))
        }
        .buttonStyle(.plain)
        .pointerCursor()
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
            iv.animates = true
            iv.imageScaling = .scaleProportionallyUpOrDown
            iv.imageFrameStyle = .none
            iv.isEditable = false
            iv.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            iv.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
            return iv
        }()

        override init(frame frameRect: NSRect) {
            super.init(frame: frameRect)
            wantsLayer = true
            layer?.masksToBounds = true
            addSubview(imageView)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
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
        } else if !nsView.imageView.animates {
            nsView.imageView.animates = true
        }
    }

    private func loadGIF(into container: AspectFillContainer, coordinator: Coordinator) {
        coordinator.currentURL = url
        container.imageView.animates = false
        container.imageView.image = NSImage(contentsOf: url)
        container.imageView.animates = true
        container.updateImageViewFrame()
    }
}
