import SwiftUI
import AppKit

/// gofree 主题体系：一纸精工 · 瑞士台历 × 东方纸墨（详见 DESIGN.md）
/// 温润宣纸 #F7F5F0 / 阳极碳墨 #141416 + 唯一朱砂印焦点 #B83B24 / #D95B3D
enum Theme {
    // 唯一焦距强调色：朱砂印 #B83B24（浅）/ 烬朱印 #D95B3D（深）
    static let accent = dynamic(light: rgb(184, 59, 36), dark: rgb(217, 91, 61))
    static let accentBright = dynamic(light: rgb(204, 75, 51), dark: rgb(227, 110, 82))

    // 收敛中性语义：严守单强调色原则，非焦点语义保持墨色/纸白高对比阶
    static let jieqi = dynamic(light: rgb(28, 26, 24), dark: rgb(242, 239, 233))
    static let sunrise = dynamic(light: rgb(94, 90, 84), dark: rgb(162, 158, 150))
    static let earnings = sunrise
    static let festival = accent
    static let weekend = dynamic(
        light: NSColor(srgbRed: 28/255, green: 26/255, blue: 24/255, alpha: 0.46),
        dark: NSColor(srgbRed: 242/255, green: 239/255, blue: 233/255, alpha: 0.48)
    )
    static let rest = accent
    static let work = dynamic(light: rgb(94, 90, 84), dark: rgb(162, 158, 150))

    /// 选中日（非今日）高对比反色印章：松烟墨 #1C1A18 / 暖宣白 #F2EFE9
    static let selectedFill = dynamic(light: rgb(28, 26, 24), dark: rgb(242, 239, 233))
    static let selectedInk = dynamic(light: rgb(247, 245, 240), dark: rgb(20, 20, 22))

    /// 一体舞台底色：温润宣纸 #F7F5F0 / 阳极碳墨 #141416
    static let surface: Color = dynamic(
        light: NSColor(srgbRed: 247/255, green: 245/255, blue: 240/255, alpha: 0.99),
        dark: NSColor(srgbRed: 20/255, green: 20/255, blue: 22/255, alpha: 0.99)
    )
    /// 轻量承载层
    static let cardFill = dynamic(
        light: NSColor(srgbRed: 253/255, green: 251/255, blue: 247/255, alpha: 0.90),
        dark: NSColor(srgbRed: 28/255, green: 28/255, blue: 32/255, alpha: 0.90)
    )
    static let cardStroke = dynamic(
        light: NSColor(srgbRed: 28/255, green: 26/255, blue: 24/255, alpha: 0.10),
        dark: NSColor(srgbRed: 242/255, green: 239/255, blue: 233/255, alpha: 0.10)
    )
    /// 悬停浮层与独立弹窗卡片：#FDFBF7 / #1C1C20
    static let cardSolid = dynamic(
        light: rgb(253, 251, 247),
        dark: rgb(28, 28, 32)
    )
    static let cardSolidStroke = dynamic(
        light: NSColor(srgbRed: 28/255, green: 26/255, blue: 24/255, alpha: 0.13),
        dark: NSColor(srgbRed: 242/255, green: 239/255, blue: 233/255, alpha: 0.14)
    )
    /// 压印悬停与内嵌槽：#EDEAE3 / #1F1F23
    static let tileFill = dynamic(
        light: NSColor(srgbRed: 237/255, green: 234/255, blue: 227/255, alpha: 0.72),
        dark: NSColor(srgbRed: 31/255, green: 31/255, blue: 35/255, alpha: 0.80)
    )
    static let tileStroke = dynamic(
        light: NSColor(srgbRed: 28/255, green: 26/255, blue: 24/255, alpha: 0.09),
        dark: NSColor(srgbRed: 242/255, green: 239/255, blue: 233/255, alpha: 0.10)
    )
    static let innerFill = dynamic(
        light: NSColor(srgbRed: 237/255, green: 234/255, blue: 227/255, alpha: 0.90),
        dark: NSColor(srgbRed: 31/255, green: 31/255, blue: 35/255, alpha: 0.92)
    )
    static let hairline = dynamic(
        light: NSColor(srgbRed: 28/255, green: 26/255, blue: 24/255, alpha: 0.10),
        dark: NSColor(srgbRed: 242/255, green: 239/255, blue: 233/255, alpha: 0.10)
    )
    /// 次要 / 三级文字
    static let textSecondary = dynamic(
        light: NSColor(srgbRed: 94/255, green: 90/255, blue: 84/255, alpha: 1.0),
        dark: NSColor(srgbRed: 162/255, green: 158/255, blue: 150/255, alpha: 1.0)
    )
    static let textTertiary = dynamic(
        light: NSColor(srgbRed: 150/255, green: 145/255, blue: 136/255, alpha: 1.0),
        dark: NSColor(srgbRed: 107/255, green: 104/255, blue: 98/255, alpha: 1.0)
    )
    /// 星期标题
    static let weekdayHeader = dynamic(
        light: NSColor(srgbRed: 150/255, green: 145/255, blue: 136/255, alpha: 0.96),
        dark: NSColor(srgbRed: 162/255, green: 158/255, blue: 150/255, alpha: 0.72)
    )
    static let hoverFill = dynamic(
        light: NSColor(srgbRed: 28/255, green: 26/255, blue: 24/255, alpha: 0.045),
        dark: NSColor(srgbRed: 242/255, green: 239/255, blue: 233/255, alpha: 0.055)
    )

    // MARK: 独立窗口（占一事 / 定时休息 / 午休 / 易筋经 / 音乐 / 设置）

    static let divineAccent = accent
    static let divineSurface = dynamic(light: rgb(247, 245, 240), dark: rgb(20, 20, 22))
    static let divineCard = dynamic(light: rgb(253, 251, 247), dark: rgb(28, 28, 32))
    static let divineCardStroke = dynamic(
        light: NSColor(srgbRed: 28/255, green: 26/255, blue: 24/255, alpha: 0.10),
        dark: NSColor(srgbRed: 242/255, green: 239/255, blue: 233/255, alpha: 0.10)
    )
    static let divineInset = dynamic(light: rgb(237, 234, 227), dark: rgb(31, 31, 35))
    static let divineHighlight = dynamic(
        light: NSColor(srgbRed: 184/255, green: 59/255, blue: 36/255, alpha: 0.08),
        dark: NSColor(srgbRed: 217/255, green: 91/255, blue: 61/255, alpha: 0.12)
    )
    static let divineInk = dynamic(light: rgb(28, 26, 24), dark: rgb(242, 239, 233))
    static let divineInkSecondary = dynamic(light: rgb(94, 90, 84), dark: rgb(162, 158, 150))
    static let divineInkTertiary = dynamic(light: rgb(150, 145, 136), dark: rgb(107, 104, 98))
    static let divineHairline = dynamic(
        light: NSColor(srgbRed: 28/255, green: 26/255, blue: 24/255, alpha: 0.10),
        dark: NSColor(srgbRed: 242/255, green: 239/255, blue: 233/255, alpha: 0.10)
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
            light: NSColor(srgbRed: 94/255, green: 90/255, blue: 84/255, alpha: 0.88),
            dark: NSColor(srgbRed: 162/255, green: 158/255, blue: 150/255, alpha: 0.82)
        )
        }
    }
}
