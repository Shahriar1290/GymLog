import SwiftUI

/// The GymLog logo drawn in code: a dumbbell inside a progress ring.
/// Same artwork as Assets/AppIcon-1024.png, so it stays sharp at any size.
struct LogoMark: View {
    var size: CGFloat = 96
    /// false: orange tile with a white symbol (app icon look).
    /// true:  white tile with an orange symbol (for use on the orange header).
    var inverted = false

    var body: some View {
        let u = size / 1024                                   // scale from the 1024-point design grid
        let symbol: Color = inverted ? AppTheme.accent : .white

        ZStack {
            RoundedRectangle(cornerRadius: size * 0.225, style: .continuous)
                .fill(inverted ? AnyShapeStyle(Color.white) : AnyShapeStyle(AppTheme.gradient))

            // Progress ring: faint full circle + bright 75% arc
            Circle()
                .stroke(symbol.opacity(0.28), lineWidth: 44 * u)
                .frame(width: 660 * u, height: 660 * u)
            Circle()
                .trim(from: 0, to: 0.75)
                .stroke(symbol, style: StrokeStyle(lineWidth: 44 * u, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 660 * u, height: 660 * u)

            // Dumbbell: bar + inner plates + outer plates, tilted 30°
            ZStack {
                piece(360 * u, 40 * u, 20 * u, x: 0)
                piece(60 * u, 240 * u, 30 * u, x: -110 * u)
                piece(60 * u, 240 * u, 30 * u, x: 110 * u)
                piece(44 * u, 160 * u, 22 * u, x: -178 * u)
                piece(44 * u, 160 * u, 22 * u, x: 178 * u)
            }
            .foregroundStyle(symbol)
            .rotationEffect(.degrees(-30))
        }
        .frame(width: size, height: size)
        .accessibilityLabel("GymLog logo")
    }

    private func piece(_ w: CGFloat, _ h: CGFloat, _ radius: CGFloat, x: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .frame(width: w, height: h)
            .offset(x: x)
    }
}
