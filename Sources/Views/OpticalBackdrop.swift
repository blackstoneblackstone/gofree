import SwiftUI

/// 一体哑光实体纸墨舞台：温润宣纸 #F7F5F0（浅）或阳极碳墨 #141416（深），仅保留极微弱纸面漫射釉光
struct OpticalBackdrop: View {
    @Environment(\.colorScheme) private var scheme

    private var isDark: Bool { scheme == .dark }

    var body: some View {
        ZStack {
            Theme.surface

            LinearGradient(
                colors: [
                    isDark
                        ? Color.white.opacity(0.025)
                        : Color.white.opacity(0.32),
                    Color.clear
                ],
                startPoint: .top,
                endPoint: .center
            )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// 制表节奏刻度标尺：逢 5 加长，两端正弦平滑渐隐，以单一点亮焦距色标记当前选中进度
struct RhythmicTickRule: View {
    var progress: Double
    var tickCount: Int = 30

    @Environment(\.colorScheme) private var scheme

    private var isDark: Bool { scheme == .dark }

    var body: some View {
        let clamped = min(max(progress, 0.0), 1.0)
        Canvas { context, size in
            let pad: CGFloat = 2
            let usableW = max(1, size.width - pad * 2)
            let baselineY = size.height - 2
            let activeIndex = Int((clamped * Double(tickCount)).rounded())

            for i in 0...tickCount {
                let u = Double(i) / Double(max(1, tickCount))
                let x = pad + CGFloat(u) * usableW
                let isFifth = (i % 5 == 0)
                let isActive = (i == activeIndex)
                let endFade = 0.16 + 0.84 * sin(u * .pi)
                let height: CGFloat = isActive ? 9 : (isFifth ? 7.5 : 4)

                let color: Color
                if isActive {
                    color = Theme.accent
                } else {
                    let baseAlpha = (isFifth ? 0.34 : 0.14) * endFade
                    color = (isDark ? Color(red: 242/255, green: 239/255, blue: 233/255) : Color(red: 28/255, green: 26/255, blue: 24/255))
                        .opacity(baseAlpha)
                }

                var tick = Path()
                tick.move(to: CGPoint(x: x, y: baselineY))
                tick.addLine(to: CGPoint(x: x, y: baselineY - height))
                context.stroke(
                    tick,
                    with: .color(color),
                    style: StrokeStyle(lineWidth: (isFifth || isActive) ? 1.1 : 0.75, lineCap: .round)
                )
            }

            let dotX = pad + CGFloat(clamped) * usableW
            let dotRect = CGRect(x: dotX - 1.5, y: baselineY - 11.5, width: 3, height: 3)
            context.fill(Path(ellipseIn: dotRect), with: .color(Theme.accent))
        }
        .frame(height: 14)
        .accessibilityHidden(true)
    }
}

/// 浮层卡片修饰器：仅用于悬浮解释卡等需要浮于纸面之上的独立层
private struct InstrumentCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 10
    var focused: Bool = false

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Theme.cardSolid)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(Theme.cardSolidStroke, lineWidth: 0.75)
                    )
                    .dinggaoShadow(focused: focused)
            )
    }
}

/// 永恒微动效呼吸点：仅用于真实运行中的休息倒计时 / 专注音乐播放态（非活跃或视图消失时停用动画以零耗电）
struct LivePulseDot: View {
    var color: Color = Theme.accent
    var size: CGFloat = 4.5
    var animated: Bool = true
    @State private var pulsing = false

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .scaleEffect(animated && pulsing ? 1.32 : 1.0)
            .opacity(animated && pulsing ? 0.42 : 0.95)
            .onAppear { startIfNeeded() }
            .onChange(of: animated) { _, newValue in
                if newValue {
                    startIfNeeded()
                } else {
                    stopAnimation()
                }
            }
            .onDisappear { stopAnimation() }
            .accessibilityHidden(true)
    }

    private func startIfNeeded() {
        guard animated else { return }
        withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
            pulsing = true
        }
    }

    private func stopAnimation() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            pulsing = false
        }
    }
}

private struct DinggaoShadowModifier: ViewModifier {
    let focused: Bool
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let isDark = scheme == .dark
        content
            .shadow(
                color: Color.black.opacity(isDark ? (focused ? 0.34 : 0.20) : (focused ? 0.10 : 0.05)),
                radius: focused ? 10 : 6,
                x: 0,
                y: focused ? 4 : 2
            )
    }
}

extension View {
    /// 克制中性漫反射影（无彩色外发光）
    func dinggaoShadow(focused: Bool = false) -> some View {
        modifier(DinggaoShadowModifier(focused: focused))
    }

    /// 独立浮层卡片容器
    func instrumentCard(cornerRadius: CGFloat = 10, focused: Bool = false) -> some View {
        modifier(InstrumentCardModifier(cornerRadius: cornerRadius, focused: focused))
    }
}
