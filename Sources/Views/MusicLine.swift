import SwiftUI

/// 专注音乐状态一行（放进主弹窗，视觉与 WeatherLine / RestLine 对齐）
struct MusicLine: View {
    @Bindable var manager: FocusMusicManager
    var onOpen: () -> Void

    @State private var hovering = false

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: manager.isPlaying ? "waveform" : "headphones")
                .font(.system(size: 12, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(manager.isPlaying ? Theme.accent : Theme.work)
                .frame(width: 18)
                .accessibilityHidden(true)

            Text(titleText)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.primary)
                .lineLimit(1)

            if let sub = subText {
                Text(sub)
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.textTertiary)
                    .monospacedDigit()
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            if manager.currentTrack != nil {
                Button {
                    manager.togglePlayPause()
                } label: {
                    Image(systemName: manager.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundStyle(manager.isPlaying ? Color.white : Theme.accent)
                        .frame(width: 22, height: 20)
                        .background {
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(manager.isPlaying ? Theme.accent : Theme.accent.opacity(0.14))
                        }
                }
                .buttonStyle(.plain)
                .pointerCursor()
                .help(manager.isPlaying ? "暂停音乐" : "播放工作音乐")

                if manager.tracks.count > 1 {
                    Button {
                        manager.nextTrack()
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Theme.textSecondary)
                            .frame(width: 22, height: 20)
                            .background {
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .fill(Theme.innerFill)
                            }
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                    .help("下一首")
                }
            } else {
                Text("添加音乐")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.work)
                    .padding(.horizontal, 7)
                    .frame(height: 20)
                    .background {
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(Theme.work.opacity(0.13))
                    }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(hovering ? Theme.hoverFill : Theme.tileFill)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Theme.tileStroke, lineWidth: 0.5)
        }
        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .onTapGesture {
            onOpen()
        }
        .onHover { hovering = $0 }
        .pointerCursor()
    }

    private var titleText: String {
        if manager.isDownloading {
            return manager.downloadStatus ?? "正在下载工作音乐…"
        }
        if let track = manager.currentTrack {
            return track.title
        }
        return "专注音乐 · 支持 YouTube 下载"
    }

    private var subText: String? {
        guard !manager.isDownloading, manager.currentTrack != nil else { return nil }
        if manager.isPlaying {
            return FocusTrack.formatTime(manager.currentTime)
        }
        return nil
    }
}
