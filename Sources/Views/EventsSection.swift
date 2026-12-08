import SwiftUI

/// 选中日期的 EventKit 日程
struct EventsSection: View {
    var service: CalendarService

    private static let maxEvents = 5

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Text("系统日程")
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary)
                    .tracking(0.5)
                Spacer(minLength: 0)
                if service.isRequesting {
                    ProgressView().controlSize(.mini)
                }
            }

            if let error = service.errorMessage {
                Text(error)
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.textSecondary)
            } else if service.events.isEmpty {
                Text("这一天没有日程")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.textTertiary)
            } else {
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(service.events.prefix(Self.maxEvents)) { event in
                        HStack(alignment: .top, spacing: 7) {
                            RoundedRectangle(cornerRadius: 1.5)
                                .fill(event.color)
                                .frame(width: 3)
                                .frame(maxHeight: .infinity)
                                .accessibilityHidden(true)
                            Text(event.timeText)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(Theme.textTertiary)
                                .frame(width: 78, alignment: .leading)
                            Text(event.title)
                                .font(.system(size: 11))
                                .lineLimit(2)
                            Spacer(minLength: 0)
                        }
                        .frame(minHeight: 14)
                        .accessibilityElement(children: .combine)
                    }
                }
                if service.events.count > Self.maxEvents {
                    Text(verbatim: "还有 \(service.events.count - Self.maxEvents) 项日程")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
        }
    }
}
