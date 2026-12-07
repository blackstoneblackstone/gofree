import SwiftUI

/// 自由光学双舞台背景：深曜石黑 #0B0B10 或冷白 #F8F9FB，叠加极淡天顶辉光与斜向炽橙气流细丝
struct OpticalBackdrop: View {
    @Environment(\.colorScheme) private var scheme

    private var isDark: Bool { scheme == .dark }

    var body: some View {
        ZStack {
            (isDark
                ? Color(red: 11.0 / 255.0, green: 11.0 / 255.0, blue: 16.0 / 255.0)
                : Color(red: 248.0 / 255.0, green: 249.0 / 255.0, blue: 251.0 / 255.0))

            RadialGradient(
                colors: [
                    isDark
                        ? Color(red: 22.0 / 255.0, green: 24.0 / 255.0, blue: 34.0 / 255.0).opacity(0.65)
                        : Color.white.opacity(0.90),
                    Color.clear
                ],
                center: .topTrailing,
                startRadius: 12,
                endRadius: 340
            )

            Canvas { context, size in
                let accentColor = isDark
                    ? Color(red: 1.0, green: 90.0 / 255.0, blue: 31.0 / 255.0).opacity(0.08)
                    : Color(red: 224.0 / 255.0, green: 71.0 / 255.0, blue: 16.0 / 255.0).opacity(0.05)

                var path = Path()
                path.move(to: CGPoint(x: size.width * 0.18, y: 0))
                path.addQuadCurve(
                    to: CGPoint(x: size.width, y: size.height * 0.72),
                    control: CGPoint(x: size.width * 0.64, y: size.height * 0.28)
                )
                context.stroke(
                    path,
                    with: .color(accentColor),
                    style: StrokeStyle(lineWidth: 1.2, lineCap: .round)
                )
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// 节奏刻度标尺：逢 5 加长加亮，两端按正弦平滑渐隐，仅以单一点亮炽橙聚焦当前进度
struct RhythmicTickRule: View {
    var progress: Double
    var tickCount: Int = 30

    @Environment(\.colorScheme) private var scheme

    private var isDark: Bool { scheme == .dark }

    var body: some View {
        let clamped = min(max(progress, 0.0), 1.0)
        Canvas { context, size in
            let pad: CGFloat = 4
            let usableW = max(1, size.width - pad * 2)
            let baselineY = size.height - 2
            let activeIndex = Int((clamped * Double(tickCount)).rounded())

            for i in 0...tickCount {
                let u = Double(i) / Double(max(1, tickCount))
                let x = pad + CGFloat(u) * usableW
                let isFifth = (i % 5 == 0)
                let isActive = (i == activeIndex)
                let endFade = 0.12 + 0.88 * sin(u * .pi)
                let height: CGFloat = isActive ? 11 : (isFifth ? 9.5 : 5)

                let color: Color
                if isActive {
                    color = Theme.accent
                } else {
                    let baseAlpha = (isFifth ? 0.48 : 0.20) * endFade
                    color = (isDark ? Color(red: 247/255, green: 247/255, blue: 250/255) : Color(red: 11/255, green: 11/255, blue: 16/255))
                        .opacity(baseAlpha)
                }

                var tick = Path()
                tick.move(to: CGPoint(x: x, y: baselineY))
                tick.addLine(to: CGPoint(x: x, y: baselineY - height))
                context.stroke(
                    tick,
                    with: .color(color),
                    style: StrokeStyle(lineWidth: (isFifth || isActive) ? 1.2 : 0.8, lineCap: .round)
                )
            }

            let dotX = pad + CGFloat(clamped) * usableW
            let dotRect = CGRect(x: dotX - 1.75, y: baselineY - 13.5, width: 3.5, height: 3.5)
            context.fill(Path(ellipseIn: dotRect), with: .color(Theme.accent))
        }
        .frame(height: 16)
        .accessibilityHidden(true)
    }
}

private struct DinggaoShadowModifier: ViewModifier {
    let focused: Bool
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let isDark = scheme == .dark
        content
            .shadow(
                color: Color.black.opacity(isDark ? (focused ? 0.42 : 0.24) : (focused ? 0.12 : 0.07)),
                radius: focused ? 18 : 10,
                x: 0,
                y: focused ? 7 : 3
            )
            .shadow(
                color: Theme.accent.opacity(focused ? (isDark ? 0.20 : 0.14) : (isDark ? 0.08 : 0.05)),
                radius: focused ? 10 : 6,
                x: 0,
                y: 2
            )
    }
}

extension View {
    /// 两层影：中性环境影 + 极淡炽橙透射影
    func dinggaoShadow(focused: Bool = false) -> some View {
        modifier(DinggaoShadowModifier(focused: focused))
    }
}
