import SwiftUI

/// 克制细线功能网格（2×4）：平静单色排列，仅在悬停聚焦时亮起单一炽橙焦距条。
struct ActionBar: View {
    var onDivination: () -> Void
    var onRest: () -> Void
    var onNap: () -> Void
    var onYiJinJing: () -> Void
    var onMusic: () -> Void
    var onExpanded: () -> Void
    var onRefresh: () -> Void
    var onSettings: () -> Void

    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                ActionBarItem(title: "占一卦", systemName: "sparkles", isFocalDefault: true, action: onDivination)
                ActionBarItem(title: "歇一下", systemName: "cup.and.saucer.fill", action: onRest)
                ActionBarItem(title: "午休", systemName: "moon.stars.fill", action: onNap)
                ActionBarItem(title: "易筋经", systemName: "figure.martial.arts", action: onYiJinJing)
            }
            HStack(spacing: 4) {
                ActionBarItem(title: "音乐", systemName: "headphones", action: onMusic)
                ActionBarItem(title: "两月", systemName: "calendar.day.timeline.left", action: onExpanded)
                ActionBarItem(title: "刷新", systemName: "arrow.clockwise", action: onRefresh)
                ActionBarItem(title: "设置", systemName: "gearshape.fill", action: onSettings)
            }
        }
    }
}

private struct ActionBarItem: View {
    let title: String
    let systemName: String
    var isFocalDefault: Bool = false
    let action: () -> Void

    @State private var hovering = false

    var body: some View {
        Button {
            action()
        } label: {
            VStack(spacing: 3) {
                Rectangle()
                    .fill(hovering ? Theme.accent : (isFocalDefault ? Theme.accent.opacity(0.45) : Color.clear))
                    .frame(width: hovering ? 20 : 12, height: 1.5)
                    .padding(.bottom, 1)

                Image(systemName: systemName)
                    .font(.system(size: 12.5, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(hovering ? Theme.accent : (isFocalDefault ? Theme.accent : Theme.textSecondary))
                    .symbolEffect(.bounce, value: hovering)
                    .accessibilityHidden(true)

                Text(title)
                    .font(.system(size: 10, weight: hovering ? .semibold : .medium))
                    .foregroundStyle(hovering ? Color.primary : Theme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(hovering ? Theme.hoverFill : Color.clear)
            }
            .animation(.spring(response: 0.24, dampingFraction: 0.72), value: hovering)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .pointerCursor()
    }
}
