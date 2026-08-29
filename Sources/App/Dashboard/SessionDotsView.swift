import SwiftUI

/// Filled dots = sessions still available, hollow = already used.
struct SessionDotsView: View {
    let total: Int
    let remaining: Int

    var body: some View {
        HStack(spacing: 14) {
            ForEach(0..<max(total, 0), id: \.self) { index in
                Circle()
                    .strokeBorder(.tint, lineWidth: 3)
                    .background(Circle().fill(index < remaining ? AnyShapeStyle(.tint) : AnyShapeStyle(.clear)))
                    .frame(width: 26, height: 26)
            }
        }
        .accessibilityLabel("\(remaining) of \(total) sessions remaining")
    }
}
