import SwiftUI

public struct ProModalView: View {
    @Environment(\.dismiss) private var dismiss

    private let features: [String] = [
        "Unlock all 100+ Cartoon & AnimeGAN filters",
        "Ultra-HD 4K Export with zero compression",
        "Unlimited Caricature Big Head & Chin Warping",
        "Custom Blister Pack Action Figure & Poster badges",
        "Zero Ads & 100% Offline On-Device Processing"
    ]

    public init() {}

    public var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()

            VStack(spacing: 18) {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }

                ZStack {
                    Circle()
                        .fill(AppTheme.brandGradient)
                        .frame(width: 64, height: 64)
                        .shadow(color: AppTheme.accentPink.opacity(0.55), radius: 18, x: 0, y: 0)
                    Image(systemName: "crown.fill")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(spacing: 4) {
                    Text("Cartoonify PRO")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text("Unlock unlimited creative power on your iPhone")
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textSecondary)
                }

                VStack(alignment: .leading, spacing: 12) {
                    ForEach(features, id: \.self) { feature in
                        HStack(spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(AppTheme.accentNeonGreen.opacity(0.2))
                                    .frame(width: 22, height: 22)
                                Image(systemName: "checkmark")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(AppTheme.accentNeonGreen)
                            }
                            Text(feature)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white.opacity(0.92))
                        }
                    }
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                        Text("Activated (Full Version)")
                    }
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(AppTheme.brandGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: AppTheme.accentPink.opacity(0.45), radius: 14, x: 0, y: 4)
                }
                .buttonStyle(.plain)
            }
            .padding(24)
        }
    }
}
