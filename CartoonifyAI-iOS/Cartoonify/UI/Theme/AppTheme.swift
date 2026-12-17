import SwiftUI

public enum AppTheme {
    // MARK: - Core Colors (matching reference-web/src/index.css)
    public static let bgPrimary = Color(hex: 0x0A0C14)
    public static let bgSecondary = Color(hex: 0x121526)
    public static let bgTertiary = Color(hex: 0x1B2038)
    public static let bgGlass = Color(red: 22.0 / 255.0, green: 26.0 / 255.0, blue: 44.0 / 255.0, opacity: 0.72)
    public static let bgGlassHeavy = Color(red: 14.0 / 255.0, green: 17.0 / 255.0, blue: 30.0 / 255.0, opacity: 0.88)

    public static let borderGlass = Color.white.opacity(0.08)
    public static let borderGlassBright = Color.white.opacity(0.18)

    public static let accentCyan = Color(hex: 0x00F2FE)
    public static let accentBlue = Color(hex: 0x4FACFE)
    public static let accentPurple = Color(hex: 0x7928CA)
    public static let accentPink = Color(hex: 0xFF007F)
    public static let accentGold = Color(hex: 0xFFB703)
    public static let accentGreen = Color(hex: 0x06D6A0)
    public static let accentNeonGreen = Color(hex: 0x38EF7D)

    public static let textPrimary = Color.white
    public static let textSecondary = Color(hex: 0x94A3B8)
    public static let textMuted = Color(hex: 0x64748B)

    // MARK: - Gradients
    public static let brandGradient = LinearGradient(
        colors: [Color(hex: 0x7928CA), Color(hex: 0xFF007F), Color(hex: 0xFF8A00)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    public static let cyanBlueGradient = LinearGradient(
        colors: [Color(hex: 0x00F2FE), Color(hex: 0x4FACFE)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    public static let purplePinkGradient = LinearGradient(
        colors: [Color(hex: 0x8A2BE2), Color(hex: 0xFF1493)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    public static let shareGradient = LinearGradient(
        colors: [Color(hex: 0xA855F7), Color(hex: 0x8B5CF6)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    public static let saveGradient = LinearGradient(
        colors: [Color(hex: 0x9333EA), Color(hex: 0x7C3AED)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    public static let goldGradient = LinearGradient(
        colors: [Color(hex: 0xFFB703), Color(hex: 0xFB8500)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    public static let aiBadgeGradient = LinearGradient(
        colors: [Color(hex: 0x00B4D8), Color(hex: 0x0077B6)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

public extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
