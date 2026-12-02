import AppKit
import AVFoundation
import SwiftUI

/// 「歇一下」分步真人视频演示舞台：
/// 每个休息步骤对应一段独立循环短片，默认静音播放，右上角可随时切换环境音，窗口收起时自动暂停零耗电。
struct RestStepVideoView: View {
    let activity: RestActivity
    let stepIndex: Int
    var height: CGFloat = 206
    var onSelectStep: ((Int) -> Void)? = nil

    @AppStorage("restVideoMuted") private var isMuted: Bool = true

    private var clampedStepIndex: Int {
        guard !activity.steps.isEmpty else { return 0 }
        return min(max(0, stepIndex), activity.steps.count - 1)
    }

    private var currentStep: RestStep? {
        guard !activity.steps.isEmpty else { return nil }
        return activity.steps[clampedStepIndex]
    }

    private var resourceName: String {
        activity.videoResourceName(forStepIndex: clampedStepIndex)
    }

    private var tint: Color {
        activity.category.tint
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                RadialGradient(
                    colors: [
                        tint.opacity(0.18),
                        tint.opacity(0.04),
                        .clear
                    ],
                    center: UnitPoint(x: 0.5, y: 0.48),
                    startRadius: 8,
                    endRadius: height * 0.95
                )

                if let poster = RestLoopingVideoNSView.posterImage(for: resourceName) {
                    Image(nsImage: poster)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: max(136, height - 30))
                        .clipped()
                }

                RestLoopingVideoRepresentable(
                    resourceName: resourceName,
                    isMuted: isMuted
                )

                // 顶部轻透浮层：左侧步骤指示/切换胶囊，右侧静音开关按钮
                VStack {
                    HStack(spacing: 6) {
                        stepSwitcherPill

                        Spacer(minLength: 6)

                        muteToggleButton
                    }
                    .padding(8)

                    Spacer(minLength: 0)
                }
            }
            .frame(height: max(136, height - 30))
            .clipped()

            // 底部当前步骤动作提示条
            HStack(spacing: 5) {
                Image(systemName: activity.icon)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(tint)
                Text(bottomCaptionText)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Color.primary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity)
            .frame(height: 30)
            .background(Theme.cardSolid.opacity(0.62))
            .overlay(alignment: .top) {
                Hairline()
            }
        }
        .background(Theme.divineInset)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(tint.opacity(0.22), lineWidth: 0.8)
        }
    }

    private var bottomCaptionText: String {
        if let step = currentStep {
            return "步骤 \(step.id)：\(step.title) · \(step.durationLabel)"
        }
        return activity.visualCue
    }

    @ViewBuilder
    private var stepSwitcherPill: some View {
        if activity.steps.count > 1 {
            HStack(spacing: 3) {
                ForEach(Array(activity.steps.enumerated()), id: \.element.id) { idx, step in
                    let active = idx == clampedStepIndex
                    Button {
                        onSelectStep?(idx)
                    } label: {
                        Text(active ? "第\(step.id)步" : "\(step.id)")
                            .font(.system(size: 9.5, weight: active ? .bold : .semibold, design: .rounded))
                            .foregroundStyle(active ? Color.white : Color.white.opacity(0.82))
                            .padding(.horizontal, active ? 7 : 5.5)
                            .frame(height: 19)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(active ? tint : Color.white.opacity(0.14))
                            }
                    }
                    .buttonStyle(.plain)
                    .disabled(onSelectStep == nil)
                    .pointerCursor()
                }
            }
            .padding(2.5)
            .background {
                Capsule(style: .continuous)
                    .fill(Color.black.opacity(0.42))
            }
        }
    }

    private var muteToggleButton: some View {
        Button {
            isMuted.toggle()
        } label: {
            Image(systemName: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.92))
                .frame(width: 24, height: 24)
                .background {
                    Circle()
                        .fill(Color.black.opacity(0.44))
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .pointerCursor()
        .help(isMuted ? "开启片段环境音" : "静音播放")
    }
}

// MARK: - AppKit 无缝循环视频层（供 CLI 离屏截图与零闪烁切换共用）

final class RestLoopingVideoNSView: NSView {
    private let playerLayer = AVPlayerLayer()
    private var queuePlayer: AVQueuePlayer?
    private var playerLooper: AVPlayerLooper?
    private var currentResourceName: String = ""
    private var occlusionObserver: NSObjectProtocol?

    private static let posterCache = NSCache<NSString, NSImage>()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.masksToBounds = true

        playerLayer.videoGravity = .resizeAspectFill
        playerLayer.backgroundColor = CGColor.clear
        playerLayer.actions = ["bounds": NSNull(), "position": NSNull()]
        layer?.addSublayer(playerLayer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        if let occlusionObserver {
            NotificationCenter.default.removeObserver(occlusionObserver)
        }
        queuePlayer?.pause()
    }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        playerLayer.frame = bounds
        CATransaction.commit()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let occlusionObserver {
            NotificationCenter.default.removeObserver(occlusionObserver)
            self.occlusionObserver = nil
        }
        guard let window else {
            queuePlayer?.pause()
            return
        }
        occlusionObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didChangeOcclusionStateNotification,
            object: window,
            queue: .main
        ) { [weak self] _ in
            self?.syncPlaybackWithVisibility()
        }
        syncPlaybackWithVisibility()
    }

    func configure(resourceName: String, isMuted: Bool) {
        if currentResourceName != resourceName {
            currentResourceName = resourceName
            loadVideo(named: resourceName, isMuted: isMuted)
        } else {
            queuePlayer?.isMuted = isMuted
            syncPlaybackWithVisibility()
        }
    }

    private func syncPlaybackWithVisibility() {
        guard let queuePlayer else { return }
        if let window, window.occlusionState.contains(.visible) {
            if queuePlayer.timeControlStatus != .playing {
                queuePlayer.play()
            }
        } else {
            queuePlayer.pause()
        }
    }

    private func loadVideo(named resourceName: String, isMuted: Bool) {
        queuePlayer?.pause()
        playerLooper?.disableLooping()
        playerLooper = nil

        guard let url = Self.resolveVideoURL(for: resourceName) else {
            playerLayer.player = nil
            queuePlayer = nil
            return
        }

        let asset = Self.makeSeamlessComposition(from: url)
        let templateItem = AVPlayerItem(asset: asset)
        templateItem.preferredForwardBufferDuration = 2.0

        let player = AVQueuePlayer()
        player.isMuted = isMuted
        player.automaticallyWaitsToMinimizeStalling = false
        player.preventsDisplaySleepDuringVideoPlayback = false
        let looper = AVPlayerLooper(player: player, templateItem: templateItem)

        self.queuePlayer = player
        self.playerLooper = looper
        self.playerLayer.player = player
        syncPlaybackWithVisibility()
    }

    /// 在内存中将已做无缝闭环处理的短片连续拼接 24 轮（约 60~140 秒）并严格对齐音视频帧边界，
    /// 彻底消除 AVPlayerLooper 每 3 秒切换 AVPlayerItem 引发的解码器停顿与音轨差抖动。
    private static func makeSeamlessComposition(from url: URL) -> AVAsset {
        let source = AVURLAsset(url: url)
        guard let srcVideo = source.tracks(withMediaType: .video).first else {
            return source
        }
        let videoRange = srcVideo.timeRange
        guard CMTimeGetSeconds(videoRange.duration) > 0.2 else {
            return source
        }

        let composition = AVMutableComposition()
        guard let compVideo = composition.addMutableTrack(
            withMediaType: .video,
            preferredTrackID: kCMPersistentTrackID_Invalid
        ) else {
            return source
        }
        compVideo.preferredTransform = srcVideo.preferredTransform

        let srcAudio = source.tracks(withMediaType: .audio).first
        let compAudio = srcAudio != nil
            ? composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
            : nil

        var cursor = CMTime.zero
        for _ in 0..<24 {
            try? compVideo.insertTimeRange(videoRange, of: srcVideo, at: cursor)
            if let srcAudio, let compAudio {
                let clamped = CMTimeMinimum(srcAudio.timeRange.duration, videoRange.duration)
                if CMTimeGetSeconds(clamped) > 0 {
                    try? compAudio.insertTimeRange(CMTimeRange(start: .zero, duration: clamped), of: srcAudio, at: cursor)
                }
            }
            cursor = CMTimeAdd(cursor, videoRange.duration)
        }
        return composition
    }

    static func resolveVideoURL(for resourceName: String) -> URL? {
        Bundle.main.url(forResource: resourceName, withExtension: "mp4", subdirectory: "RestVideos")
            ?? Bundle.main.url(forResource: resourceName, withExtension: "mp4")
    }

    static func posterImage(for resourceName: String) -> NSImage? {
        let cacheKey = resourceName as NSString
        if let cached = posterCache.object(forKey: cacheKey) {
            return cached
        }
        guard let url = resolveVideoURL(for: resourceName) else { return nil }
        let asset = AVURLAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 960, height: 540)
        let targetTime = CMTime(seconds: 0.15, preferredTimescale: 600)
        guard let cgImage = (try? generator.copyCGImage(at: targetTime, actualTime: nil))
            ?? (try? generator.copyCGImage(at: .zero, actualTime: nil)) else {
            return nil
        }
        let image = NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))
        posterCache.setObject(image, forKey: cacheKey)
        return image
    }
}

private struct RestLoopingVideoRepresentable: NSViewRepresentable {
    let resourceName: String
    let isMuted: Bool

    func makeNSView(context: Context) -> RestLoopingVideoNSView {
        let view = RestLoopingVideoNSView(frame: .zero)
        view.configure(resourceName: resourceName, isMuted: isMuted)
        return view
    }

    func updateNSView(_ nsView: RestLoopingVideoNSView, context: Context) {
        nsView.configure(resourceName: resourceName, isMuted: isMuted)
    }
}
