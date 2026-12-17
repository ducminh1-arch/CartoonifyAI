import SwiftUI

public struct LaunchScreenView: View {
    public init() {}

    public var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()

            // Subtle ambient radial glow matching dark-glass brand theme
            RadialGradient(
                colors: [
                    AppTheme.accentPurple.opacity(0.28),
                    AppTheme.accentCyan.opacity(0.08),
                    Color.clear
                ],
                center: .center,
                startRadius: 20,
                endRadius: 260
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(AppTheme.brandGradient)
                        .frame(width: 92, height: 92)
                        .shadow(color: AppTheme.accentPink.opacity(0.45), radius: 24, x: 0, y: 8)

                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(spacing: 6) {
                    Text("Cartoonify AI")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, AppTheme.accentCyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    HStack(spacing: 6) {
                        Circle()
                            .fill(AppTheme.accentNeonGreen)
                            .frame(width: 7, height: 7)
                        Text("100% OFFLINE ON-DEVICE AI")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(AppTheme.accentNeonGreen)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(AppTheme.accentNeonGreen.opacity(0.12))
                    .clipShape(Capsule())
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Cartoonify AI loading")
    }
}
