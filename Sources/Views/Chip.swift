import SwiftUI

struct Chip: View {
    let text: String
    let color: Color
    var help: String = ""

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 3.5, height: 3.5)
            Text(text)
                .font(.system(size: 9.5, weight: .semibold))
                .foregroundStyle(color)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(color.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .strokeBorder(color.opacity(0.24), lineWidth: 0.75)
                )
        )
        .help(help)
    }
}
