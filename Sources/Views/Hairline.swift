import SwiftUI

/// 克制极细结构分隔线（0.5pt）
struct Hairline: View {
    var inset: CGFloat = 0

    var body: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: 0.5)
            .padding(.horizontal, inset)
    }
}
