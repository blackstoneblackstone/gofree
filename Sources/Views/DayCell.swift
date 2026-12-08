import SwiftUI

struct DayCell: View {
    static let height: CGFloat = 38

    let cell: CalendarCell
    let month: Int
    let isSelected: Bool
    let isToday: Bool
    var marketBadge: MarketBadge?

    private static let shortWeekdays = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]

    @State private var hovering = false

    var body: some View {
        VStack(spacing: 0.5) {
            Text("\(cell.day)")
                .font(.system(size: 14, weight: isSelected || isToday ? .semibold : .medium))
                .monospacedDigit()
                .foregroundStyle(numberColor)
            Text(cell.label)
                .font(.system(size: 8.5, weight: cell.kind == .lunar ? .regular : .medium))
                .foregroundStyle(labelColor)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .frame(maxWidth: .infinity)
        .frame(height: Self.height)
        .background(background)
        .overlay(alignment: .bottom) { selectionOrJieqiTick }
        .overlay(alignment: .topTrailing) { badge }
        .overlay(alignment: .bottomLeading) { marketDot }
        .animation(.easeOut(duration: 0.14), value: hovering)
        .animation(.spring(response: 0.24, dampingFraction: 0.80), value: isSelected)
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .pointerCursor()
        .help(helpText)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(helpText)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var numberColor: Color {
        if isSelected { return isToday ? .white : Theme.selectedInk }
        if isToday { return Theme.accent }
        if cell.isWeekend { return Theme.weekend }
        return Theme.divineInk
    }

    private var labelColor: Color {
        if isSelected { return (isToday ? Color.white : Theme.selectedInk).opacity(0.84) }
        return Theme.labelColor(cell.kind)
    }

    private var helpText: String {
        let weekday = Self.shortWeekdays[max(0, min(6, cell.weekday - 1))]
        var text = "\(month)月\(cell.day)日 \(weekday) · \(cell.label)"
        if cell.isRest { text += " · 休" }
        if cell.isWork { text += " · 班" }
        switch marketBadge {
        case .marketClosed: text += " · 美股休市"
        case .fomc: text += " · FOMC 议息决议"
        case .earnings: text += " · 美股财报日"
        case .quadWitching: text += " · 期权到期（四巫日）"
        case .optionExpiry: text += " · 期权到期"
        case nil: break
        }
        return text
    }

    @ViewBuilder
    private var background: some View {
        RoundedRectangle(cornerRadius: 7, style: .continuous)
            .fill(fillColor)
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(Theme.accent.opacity(isToday && !isSelected ? 0.80 : 0), lineWidth: 1)
            )
    }

    private var fillColor: Color {
        if isSelected { return isToday ? Theme.accent : Theme.selectedFill }
        if hovering { return Theme.innerFill }
        return .clear
    }

    @ViewBuilder
    private var selectionOrJieqiTick: some View {
        if isSelected && !isToday {
            Circle()
                .fill(Theme.accent)
                .frame(width: 3, height: 3)
                .padding(.bottom, 2)
        } else if !isSelected && cell.kind == .jieqi {
            Rectangle()
                .fill(Theme.divineInk.opacity(0.45))
                .frame(width: 8, height: 1)
                .padding(.bottom, 2)
        }
    }

    /// 左下角美股事件圆点：财报 / FOMC 决议 / 期权到期；休市日画空心圈以区分
    @ViewBuilder
    private var marketDot: some View {
        if let badge = marketBadge {
            Group {
                if badge == .marketClosed {
                    Circle()
                        .strokeBorder(isSelected ? (isToday ? Color.white : Theme.selectedInk).opacity(0.85)
                                                 : Theme.textSecondary.opacity(0.65),
                                      lineWidth: 0.9)
                } else {
                    Circle().fill(marketDotColor(badge))
                }
            }
            .frame(width: 3.5, height: 3.5)
            .padding(.leading, 4)
            .padding(.bottom, 4)
        }
    }

    private func marketDotColor(_ badge: MarketBadge) -> Color {
        if isSelected { return (isToday ? Color.white : Theme.selectedInk).opacity(0.85) }
        switch badge {
        case .marketClosed: return Theme.textSecondary
        case .fomc: return Theme.accent
        case .earnings: return Theme.divineInk.opacity(0.50)
        case .quadWitching: return Theme.textTertiary
        case .optionExpiry: return Theme.textTertiary.opacity(0.60)
        }
    }

    @ViewBuilder
    private var badge: some View {
        if cell.isRest || cell.isWork {
            Text(cell.isRest ? "休" : "班")
                .font(.system(size: 7.5, weight: .semibold, design: .monospaced))
                .foregroundStyle(
                    isSelected
                        ? (isToday ? Color.white : Theme.selectedInk).opacity(0.90)
                        : (cell.isRest ? Theme.accent : Theme.textTertiary)
                )
                .padding(.trailing, 4)
                .padding(.top, 2.5)
        }
    }
}
