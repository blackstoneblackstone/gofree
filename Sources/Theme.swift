import SwiftUI
import AppKit

/// gofree 主题体系：定稿光学双舞台 · 深黑 #0B0B10 / 冷白 #F8F9FB + 炽橙单焦点
enum Theme {
    // 唯一焦距强调色：炽橙（与官网 #FF5A1F / #FF7238 / #E04710 保持一致）
    static let accent = dynamic(light: rgb(224, 71, 16), dark: rgb(255, 90, 31))        // #E04710 / #FF5A1F
    static let accentBright = dynamic(light: rgb(255, 114, 56), dark: rgb(255, 114, 56)) // #FF7238

    // 收敛辅助语义：全克制单色阶或炽橙微调，禁用霓虹青柠/电光紫/粉红
    static let jieqi = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.82),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.86)
    )
    static let sunrise = dynamic(light: rgb(186, 86, 44), dark: rgb(232, 134, 92))
    static let earnings = sunrise
    static let festival = accent
    static let weekend = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.56),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.62)
    )
    static let rest = accent
    static let work = dynamic(light: rgb(92, 92, 106), dark: rgb(158, 158, 170))

    /// 舞台底色：深曜石黑 #0B0B10 / 冷白 #F8F9FB
    static let surface: Color = dynamic(
        light: NSColor(srgbRed: 248/255, green: 249/255, blue: 251/255, alpha: 0.99),
        dark: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.98)
    )
    /// 极轻透明承载层
    static let cardFill = dynamic(
        light: NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.60),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.03)
    )
    static let cardStroke = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.08),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.10)
    )
    /// 浮层卡片（悬停词条解释卡等）
    static let cardSolid = dynamic(
        light: rgb(255, 255, 255),
        dark: rgb(19, 19, 28) // #13131C
    )
    static let cardSolidStroke = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.11),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.16)
    )
    /// 轻量块填充
    static let tileFill = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.025),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.035)
    )
    static let tileStroke = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.08),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.10)
    )
    static let innerFill = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.05),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.06)
    )
    static let hairline = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.10),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.11)
    )
    /// 次要 / 三级文字
    static let textSecondary = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.66),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.72)
    )
    static let textTertiary = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.44),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.46)
    )
    /// 星期标题
    static let weekdayHeader = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.48),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.50)
    )
    static let hoverFill = dynamic(
        light: NSColor(srgbRed: 224/255, green: 71/255, blue: 16/255, alpha: 0.07),
        dark: NSColor(srgbRed: 255/255, green: 90/255, blue: 31/255, alpha: 0.10)
    )

    // MARK: 独立窗口（占一事 / 定时休息 / 午休 / 易筋经 / 音乐 / 设置）

    static let divineAccent = accent
    static let divineSurface = dynamic(light: rgb(248, 249, 251), dark: rgb(11, 11, 16))
    static let divineCard = dynamic(light: rgb(255, 255, 255), dark: rgb(19, 19, 28))
    static let divineCardStroke = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.09),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.11)
    )
    static let divineInset = dynamic(light: rgb(240, 242, 246), dark: rgb(26, 26, 38))
    static let divineHighlight = dynamic(
        light: NSColor(srgbRed: 224/255, green: 71/255, blue: 16/255, alpha: 0.08),
        dark: NSColor(srgbRed: 255/255, green: 90/255, blue: 31/255, alpha: 0.12)
    )
    static let divineInk = dynamic(light: rgb(11, 11, 16), dark: rgb(247, 247, 250))
    static let divineInkSecondary = dynamic(light: rgb(88, 90, 98), dark: rgb(174, 174, 184))
    static let divineInkTertiary = dynamic(light: rgb(138, 140, 148), dark: rgb(116, 118, 128))
    static let divineHairline = dynamic(
        light: NSColor(srgbRed: 11/255, green: 11/255, blue: 16/255, alpha: 0.10),
        dark: NSColor(srgbRed: 247/255, green: 247/255, blue: 250/255, alpha: 0.11)
    )

    static func rgb(_ r: Int, _ g: Int, _ b: Int) -> NSColor {
        NSColor(srgbRed: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: 1)
    }

    /// 随外观切换的颜色
    static func dynamic(light: NSColor, dark: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
        })
    }

    static func labelColor(_ kind: LabelKind) -> Color {
        switch kind {
        case .jieqi: return jieqi
        case .festival: return festival
        case .lunar: return dynamic(
            light: NSColor(srgbRed: 0.14, green: 0.12, blue: 0.18, alpha: 0.58),
            dark: NSColor(srgbRed: 0.88, green: 0.84, blue: 0.96, alpha: 0.66)
        )
        }
    }
}
