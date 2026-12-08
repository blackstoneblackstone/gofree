import SwiftUI

/// 「修身」面板：极简无框东方仪轨入口（占一卦 / 易筋经十二式），印在纸面上以细线分隔
struct ActionBar: View {
    @Bindable var yijinjingManager: YiJinJingManager
    var onDivination: () -> Void
    var onYiJinJing: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            PracticeRow(
                title: "占一卦",
                subtitle: "高岛易断 · 六十四卦与 AI 断事",
                actionLabel: "起卦",
                isAccent: true,
                action: onDivination
            )

            Hairline()

            PracticeRow(
                title: "易筋经十二式",
                subtitle: yijinjingSubtitle,
                actionLabel: yijinjingManager.isActive ? "继续" : "跟练",
                isAccent: false,
                action: onYiJinJing
            )
        }
    }

    private var yijinjingSubtitle: String {
        switch yijinjingManager.state {
        case .running:
            return "正在第 \(yijinjingManager.currentPosture.indexLabel)/12 式 · \(yijinjingManager.currentPosture.shortName)"
        case .paused:
            return "已暂停于第 \(yijinjingManager.currentPosture.indexLabel)/12 式 · \(yijinjingManager.currentPosture.shortName)"
        case .completed:
            return "十二式已完成 · 通调经络"
        case .idle:
            return "双视角古法导引 · \(yijinjingManager.totalMinutesLabel)"
        }
    }
}

private struct PracticeRow: View {
    let title: String
    let subtitle: String
    let actionLabel: String
    let isAccent: Bool
    let action: () -> Void

    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2.5) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.divineInk)

                    Text(subtitle)
                        .font(.system(size: 10.5))
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                HStack(spacing: 3) {
                    Text(actionLabel)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 9, weight: .semibold))
                        .offset(x: hovering ? 1 : 0, y: hovering ? -1 : 0)
                }
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(isAccent ? Theme.accent : Theme.divineInk)
                .padding(.horizontal, 9)
                .frame(height: 24)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(isAccent ? Theme.accent.opacity(hovering ? 0.14 : 0.08) : (hovering ? Theme.innerFill : Color.clear))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(isAccent ? Theme.accent.opacity(0.28) : Theme.hairline, lineWidth: 0.75)
                        )
                )
            }
            .padding(.vertical, 11)
            .padding(.horizontal, 6)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(hovering ? Theme.hoverFill : Color.clear)
            )
            .padding(.horizontal, -6)
            .animation(.easeOut(duration: 0.14), value: hovering)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .pointerCursor()
    }
}
