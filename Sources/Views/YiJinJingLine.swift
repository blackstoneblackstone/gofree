import SwiftUI

/// 易筋经跟练状态一行（跟练进行中或完成时显示在主弹窗中）
struct YiJinJingLine: View {
    @Bindable var manager: YiJinJingManager
    var onOpen: () -> Void

    @State private var hovering = false

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: manager.state == .completed ? "checkmark.circle.fill" : "figure.martial.arts")
                .font(.system(size: 12, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Theme.jieqi)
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
                    manager.toggleStartPause()
                } label: {
                    Image(systemName: manager.isRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(Theme.jieqi)
                        .frame(width: 22, height: 20)
                        .background {
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(Theme.jieqi.opacity(0.13))
                        }
                }
                .buttonStyle(.plain)
                .pointerCursor()
                .help(manager.isRunning ? "暂停跟练" : "继续跟练")
            }

            Button {
                onOpen()
            } label: {
                Text("查看")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.jieqi)
                    .padding(.horizontal, 7)
                    .frame(height: 20)
                    .background {
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(Theme.jieqi.opacity(0.13))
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
                .strokeBorder(Theme.jieqi.opacity(0.24), lineWidth: 0.6)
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
            return "易筋经 \(manager.currentPosture.indexLabel)/12 · \(manager.formattedPostureRemaining)"
        case .paused:
            return "易筋经已暂停 \(manager.currentPosture.indexLabel)/12"
        case .completed:
            return "易筋经十二式已完成"
        case .idle:
            return "易筋经十二式"
        }
    }

    private var subText: String {
        switch manager.state {
        case .running, .paused:
            return manager.currentPosture.shortName
        case .completed:
            return "通调经络 · 功德圆满"
        case .idle:
            return manager.totalMinutesLabel
        }
    }
}
