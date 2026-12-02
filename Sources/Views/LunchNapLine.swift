import SwiftUI

/// 午休 NSDR 状态一行（午休进行中或完成时显示在主弹窗中，视觉与 RestLine / MusicLine 对齐）
struct LunchNapLine: View {
    @Bindable var manager: LunchNapManager
    var onOpen: () -> Void

    @State private var hovering = false

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: manager.state == .completed ? "checkmark.circle.fill" : "moon.stars.fill")
                .font(.system(size: 12, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(manager.state == .completed ? Theme.jieqi : Theme.work)
                .frame(width: 18)
                .accessibilityHidden(true)

            Text(statusText)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.primary)
                .monospacedDigit()
                .lineLimit(1)
                .contentTransition(.numericText())

            Text(subText)
                .font(.system(size: 10))
                .foregroundStyle(Theme.textTertiary)
                .lineLimit(1)

            Spacer(minLength: 6)

            if manager.isActive {
                Button {
                    manager.togglePause()
                } label: {
                    Image(systemName: manager.isRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(Theme.work)
                        .frame(width: 22, height: 20)
                        .background {
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(Theme.work.opacity(0.13))
                        }
                }
                .buttonStyle(.plain)
                .pointerCursor()
                .help(manager.isRunning ? "暂停午休" : "继续午休")
            }

            Button {
                onOpen()
            } label: {
                Text("查看")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.work)
                    .padding(.horizontal, 7)
                    .frame(height: 20)
                    .background {
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(Theme.work.opacity(0.13))
                    }
            }
            .buttonStyle(.plain)
            .pointerCursor()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(hovering ? Theme.hoverFill : Theme.tileFill)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Theme.work.opacity(0.24), lineWidth: 0.6)
        }
        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .onTapGesture {
            onOpen()
        }
        .onHover { hovering = $0 }
        .pointerCursor()
    }

    private var statusText: String {
        switch manager.state {
        case .running:
            return "午休中 \(manager.formattedRemaining)"
        case .paused:
            return "午休已暂停 \(manager.formattedRemaining)"
        case .completed:
            return "NSDR 午休完成"
        case .idle:
            return "NSDR 午休 20 分钟"
        }
    }

    private var subText: String {
        switch manager.state {
        case .running, .paused:
            return manager.currentStage.title
        case .completed:
            return "精力已回满"
        case .idle:
            return "528Hz 引导音"
        }
    }
}
