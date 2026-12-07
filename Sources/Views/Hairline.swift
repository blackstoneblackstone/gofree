import SwiftUI

/// 两端渐隐极细发丝分隔线
struct Hairline: View {
    var inset: CGFloat = 0

    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.clear,
                        Theme.hairline,
                        Theme.hairline.opacity(1.6),
                        Theme.hairline,
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 0.75)
            .padding(.horizontal, inset)
    }
}
