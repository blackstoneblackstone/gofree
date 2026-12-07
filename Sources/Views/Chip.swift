import SwiftUI

struct Chip: View {
    let text: String
    let color: Color
    var help: String = ""

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 4, height: 4)
            Text(text)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(color)
        }
        .padding(.vertical, 1.5)
        .help(help)
    }
}
