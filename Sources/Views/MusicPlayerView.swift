import AppKit
import SwiftUI

/// 「专注音乐」主视图（横向双栏布局）：左栏播放器与 YouTube 下载器，右栏完整工作歌单
struct MusicPlayerView: View {
    @Bindable var manager: FocusMusicManager
    @State private var urlDraft = ""
    @State private var isScrubbing = false
    @State private var scrubTime: TimeInterval = 0
    @State private var isWindowVisible = true

    static let defaultWidth: CGFloat = 760
    static let defaultHeight: CGFloat = 440

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // 左栏：播放器 + YouTube 下载器
            VStack(alignment: .leading, spacing: 12) {
                nowPlayingDeck
                downloaderCard
                Spacer(minLength: 0)
            }
            .frame(width: 368)

            // 右栏：我的工作歌单（独立滚动，铺满右侧高度）
            trackListSection
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.divineSurface)
        .onAppear {
            manager.reloadLibrary()
            isWindowVisible = MusicWindow.isVisibleOrStandalone
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didChangeOcclusionStateNotification)) { note in
            if let win = note.object as? NSWindow, MusicWindow.isMusicWindow(win) {
                isWindowVisible = win.isVisible && win.occlusionState.contains(.visible)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.willCloseNotification)) { note in
            if let win = note.object as? NSWindow, MusicWindow.isMusicWindow(win) {
                isWindowVisible = false
            }
        }
    }

    // MARK: - 顶部播放器控制面板

    private var nowPlayingDeck: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                // 左侧动态频谱徽章
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Theme.accent.opacity(0.18), Theme.jieqi.opacity(0.14)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(Theme.accent.opacity(0.28), lineWidth: 0.8)
                        }

                    EqualizerBars(isPlaying: manager.isPlaying, isVisible: isWindowVisible)
                }
                .frame(width: 52, height: 52)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(manager.isPlaying ? "正在播放" : (manager.currentTrack == nil ? "暂无音乐" : "已暂停"))
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(manager.isPlaying ? Theme.accent : Theme.textTertiary)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(manager.isPlaying ? Theme.accent.opacity(0.14) : Theme.innerFill)
                            }

                        if let track = manager.currentTrack, track.sourceURL != nil {
                            Text("YouTube")
                                .font(.system(size: 9.5, weight: .medium))
                                .foregroundStyle(Theme.textTertiary)
                        }
                    }

                    Text(manager.currentTrack?.title ?? "粘贴 YouTube 链接或导入音频开始专注")
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundStyle(Color.primary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    if let artist = manager.currentTrack?.artist {
                        Text(artist)
                            .font(.system(size: 10.5))
                            .foregroundStyle(Theme.textSecondary)
                            .lineLimit(1)
                    }
                }
            }

            // 进度条与时间
            VStack(spacing: 4) {
                Slider(
                    value: Binding(
                        get: { isScrubbing ? scrubTime : manager.currentTime },
                        set: { newVal in
                            scrubTime = newVal
                            if !isScrubbing { manager.seek(to: newVal) }
                        }
                    ),
                    in: 0...max(1, manager.duration),
                    onEditingChanged: { editing in
                        isScrubbing = editing
                        if !editing {
                            manager.seek(to: scrubTime)
                        }
                    }
                )
                .tint(Theme.accent)
                .controlSize(.small)
                .disabled(manager.currentTrack == nil)

                HStack {
                    Text(FocusTrack.formatTime(isScrubbing ? scrubTime : manager.currentTime))
                    Spacer()
                    Text(FocusTrack.formatTime(manager.duration))
                }
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Theme.textTertiary)
            }

            // 播放控制按钮 + 音量
            HStack(spacing: 10) {
                Button {
                    manager.cycleLoopMode()
                } label: {
                    Image(systemName: manager.loopMode.icon)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(manager.loopMode == .list ? Theme.textSecondary : Theme.accent)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Theme.innerFill))
                }
                .buttonStyle(.plain)
                .pointerCursor()
                .help(manager.loopMode.label)

                Spacer(minLength: 4)

                Button {
                    manager.previousTrack()
                } label: {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.primary)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Theme.innerFill))
                }
                .buttonStyle(.plain)
                .disabled(manager.tracks.isEmpty)
                .pointerCursor()

                Button {
                    manager.togglePlayPause()
                } label: {
                    Image(systemName: manager.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.white)
                        .frame(width: 42, height: 42)
                        .background {
                            Circle()
                                .fill(manager.tracks.isEmpty ? Theme.textTertiary.opacity(0.4) : Theme.accent)
                                .shadow(color: Theme.accent.opacity(manager.isPlaying ? 0.35 : 0.18), radius: 8, y: 3)
                        }
                }
                .buttonStyle(.plain)
                .disabled(manager.tracks.isEmpty)
                .pointerCursor()

                Button {
                    manager.nextTrack()
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.primary)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Theme.innerFill))
                }
                .buttonStyle(.plain)
                .disabled(manager.tracks.isEmpty)
                .pointerCursor()

                Spacer(minLength: 4)

                HStack(spacing: 4) {
                    Image(systemName: manager.volume < 0.01 ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textTertiary)
                    Slider(value: $manager.volume, in: 0...1)
                        .tint(Theme.accent)
                        .controlSize(.mini)
                        .frame(width: 72)
                }
            }
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(Theme.divineCard)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .strokeBorder(Theme.divineCardStroke, lineWidth: 0.8)
        }
    }

    // MARK: - YouTube 链接下载器

    private var downloaderCard: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 6) {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                Text("从 YouTube 下载工作音乐")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.primary)
                Spacer()
                Text("本地 m4a 离线听")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.textTertiary)
            }

            HStack(spacing: 8) {
                TextField("粘贴 YouTube 链接，例如 https://www.youtube.com/watch?v=…", text: $urlDraft)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 11.5))
                    .disabled(manager.isDownloading)
                    .onSubmit { startDownload() }

                if manager.isDownloading {
                    Button {
                        manager.cancelDownload()
                    } label: {
                        Text("取消")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Theme.festival)
                            .padding(.horizontal, 12)
                            .frame(height: 26)
                            .background {
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(Theme.festival.opacity(0.14))
                            }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                } else {
                    Button {
                        startDownload()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.down")
                                .font(.system(size: 10, weight: .bold))
                            Text("下载")
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 12)
                        .frame(height: 26)
                        .background {
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(urlDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Theme.textTertiary.opacity(0.45) : Theme.accent)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(urlDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .pointerCursor()
                }
            }

            if manager.isDownloading, let progress = manager.downloadProgress {
                VStack(alignment: .leading, spacing: 4) {
                    ProgressView(value: progress)
                        .tint(Theme.accent)
                        .controlSize(.small)
                    if let status = manager.downloadStatus {
                        Text(status)
                            .font(.system(size: 10))
                            .foregroundStyle(Theme.textSecondary)
                            .monospacedDigit()
                    }
                }
            } else if let status = manager.downloadStatus {
                Text(status)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(Theme.jieqi)
            }

            if let err = manager.downloadError {
                Text(err)
                    .font(.system(size: 10.5))
                    .foregroundStyle(Theme.festival)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 8) {
                Button {
                    manager.importLocalFiles()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle")
                            .font(.system(size: 10.5))
                        Text("导入本地音频")
                            .font(.system(size: 10.5, weight: .medium))
                    }
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4.5)
                    .background {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(Theme.innerFill)
                    }
                }
                .buttonStyle(.plain)
                .pointerCursor()

                Button {
                    manager.openMusicFolder()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "folder")
                            .font(.system(size: 10.5))
                        Text("打开音频目录")
                            .font(.system(size: 10.5, weight: .medium))
                    }
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4.5)
                    .background {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(Theme.innerFill)
                    }
                }
                .buttonStyle(.plain)
                .pointerCursor()

                Button {
                    manager.reloadLibrary()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 10.5))
                        Text("刷新歌单")
                            .font(.system(size: 10.5, weight: .medium))
                    }
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4.5)
                    .background {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(Theme.innerFill)
                    }
                }
                .buttonStyle(.plain)
                .pointerCursor()

                Spacer()
            }
        }
        .padding(13)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.divineCard)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Theme.divineCardStroke, lineWidth: 0.8)
        }
    }

    // MARK: - 歌单列表

    private var trackListSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("我的工作歌单")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.primary)
                Text("\(manager.tracks.count) 首")
                    .font(.system(size: 10.5))
                    .foregroundStyle(Theme.textTertiary)
                Spacer()
            }

            if manager.tracks.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "headphones")
                        .font(.system(size: 24))
                        .foregroundStyle(Theme.textTertiary)
                    Text("歌单还是空的")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)
                    Text("在左侧粘贴任意 YouTube 专注音乐链接，或导入本地 mp3 / m4a 文件")
                        .font(.system(size: 10.5))
                        .foregroundStyle(Theme.textTertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Theme.divineCard)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Theme.divineCardStroke, lineWidth: 0.7)
                }
            } else {
                ScrollView {
                    VStack(spacing: 6) {
                        ForEach(manager.tracks) { track in
                            trackRow(track)
                        }
                    }
                    .padding(10)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Theme.divineCard)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Theme.divineCardStroke, lineWidth: 0.8)
                }
            }
        }
    }

    private func trackRow(_ track: FocusTrack) -> some View {
        let isCurrent = manager.currentTrackID == track.id
        return HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(isCurrent ? Theme.accent.opacity(0.16) : Theme.innerFill)
                Image(systemName: isCurrent && manager.isPlaying ? "waveform" : "play.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(isCurrent ? Theme.accent : Theme.textSecondary)
            }
            .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(track.title)
                    .font(.system(size: 12, weight: isCurrent ? .bold : .medium))
                    .foregroundStyle(isCurrent ? Theme.accent : Color.primary)
                    .lineLimit(1)
                Text(track.artist)
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.textTertiary)
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            Text(track.formattedDuration)
                .font(.system(size: 10.5, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Theme.textTertiary)

            Button {
                manager.deleteTrack(track)
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 10.5))
                    .foregroundStyle(Theme.textTertiary)
                    .frame(width: 24, height: 24)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .pointerCursor()
            .help("从歌单移除并删除本地音频")
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 8)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isCurrent ? Theme.accent.opacity(0.08) : Theme.divineCard)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(isCurrent ? Theme.accent.opacity(0.32) : Theme.divineCardStroke, lineWidth: isCurrent ? 0.9 : 0.6)
        }
        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .onTapGesture {
            if isCurrent {
                manager.togglePlayPause()
            } else {
                manager.play(track)
            }
        }
        .pointerCursor()
    }

    private func startDownload() {
        let link = urlDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !link.isEmpty else { return }
        manager.downloadFromYouTube(link)
        urlDraft = ""
    }
}

/// 简洁动态频谱条
private struct EqualizerBars: View {
    let isPlaying: Bool
    var isVisible: Bool = true

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.14, paused: !isPlaying || !isVisible)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            HStack(alignment: .bottom, spacing: 3.5) {
                ForEach(0..<4, id: \.self) { idx in
                    let h: CGFloat = isPlaying
                        ? 8 + 16 * CGFloat(0.5 + 0.5 * sin(t * 5.2 + Double(idx) * 1.4))
                        : [10, 16, 12, 8][idx]
                    Capsule(style: .continuous)
                        .fill(idx % 2 == 0 ? Theme.accent : Theme.jieqi)
                        .frame(width: 4, height: h)
                        .animation(.easeInOut(duration: 0.14), value: h)
                }
            }
            .frame(height: 26, alignment: .bottom)
        }
    }
}
