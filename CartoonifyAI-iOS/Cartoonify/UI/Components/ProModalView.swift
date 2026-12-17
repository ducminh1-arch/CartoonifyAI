import SwiftUI

public struct ProModalView: View {
    @Binding public var isProUnlocked: Bool
    public let onRestorePurchases: () -> Void
    public let onUnlockPro: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedPlan: SubscriptionPlan = .annual

    private let features: [String] = [
        "Unlock all 11+ PRO Cartoon & AnimeGAN styles",
        "Ultra-HD 2K & 4K exports with zero watermarks",
        "Priority offline Core ML & Neural Engine acceleration",
        "Unlimited Caricature Big Head & Chin Warping",
        "Custom Blister Pack Action Figure & Poster badges"
    ]

    public init(
        isProUnlocked: Binding<Bool>,
        onRestorePurchases: @escaping () -> Void,
        onUnlockPro: @escaping () -> Void
    ) {
        self._isProUnlocked = isProUnlocked
        self.onRestorePurchases = onRestorePurchases
        self.onUnlockPro = onUnlockPro
    }

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x1B162B), AppTheme.bgPrimary],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 18) {
                    // Dismiss Button
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 34, height: 34)
                                .background(Color.white.opacity(0.1))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    // Crown Hero Emblem
                    ZStack {
                        Circle()
                            .fill(AppTheme.goldGradient)
                            .frame(width: 68, height: 68)
                            .shadow(color: AppTheme.accentGold.opacity(0.5), radius: 20, x: 0, y: 0)
                        Image(systemName: "crown.fill")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(AppTheme.bgPrimary)
                    }

                    VStack(spacing: 4) {
                        Text("Cartoonify PRO")
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        Text("Unlock unlimited creative power 100% offline on iOS")
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }

                    // Benefit Checklist
                    VStack(alignment: .leading, spacing: 11) {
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
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.bgGlass)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(AppTheme.borderGlass, lineWidth: 1)
                    )

                    // Plan Selector Cards
                    VStack(spacing: 10) {
                        ForEach(SubscriptionPlan.allCases) { plan in
                            let isSelected = selectedPlan == plan
                            Button {
                                selectedPlan = plan
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack(spacing: 6) {
                                            Text(plan.title)
                                                .font(.system(size: 14, weight: .heavy))
                                                .foregroundColor(.white)
                                            if let badge = plan.savingsBadge {
                                                Text(badge)
                                                    .font(.system(size: 9, weight: .black))
                                                    .foregroundColor(AppTheme.bgPrimary)
                                                    .padding(.horizontal, 7)
                                                    .padding(.vertical, 2)
                                                    .background(AppTheme.goldGradient)
                                                    .clipShape(Capsule())
                                            }
                                        }
                                        Text(plan.subtitle)
                                            .font(.system(size: 11))
                                            .foregroundColor(AppTheme.textSecondary)
                                    }

                                    Spacer()

                                    Text(plan.price)
                                        .font(.system(size: 14, weight: .heavy))
                                        .foregroundColor(isSelected ? AppTheme.accentCyan : .white)
                                }
                                .padding(14)
                                .background(isSelected ? AppTheme.accentCyan.opacity(0.12) : AppTheme.bgGlass)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(
                                            isSelected ? AppTheme.accentCyan : AppTheme.borderGlass,
                                            lineWidth: isSelected ? 2 : 1
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Primary CTA
                    Button {
                        onUnlockPro()
                        dismiss()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: isProUnlocked ? "checkmark.seal.fill" : "sparkles")
                            Text(isProUnlocked ? "PRO Activated (Full Version)" : "Continue with \(selectedPlan.title)")
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(AppTheme.brandGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .shadow(color: AppTheme.accentPink.opacity(0.45), radius: 14, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)

                    // Restore Purchases & QA Mock Unlock Toggle
                    HStack {
                        Button("Restore Purchases") {
                            onRestorePurchases()
                            dismiss()
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppTheme.accentCyan)

                        Spacer()

                        Toggle("QA Mock Unlock", isOn: $isProUnlocked)
                            .labelsHidden()
                            .tint(AppTheme.accentGold)
                        Text("QA Mock PRO")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(AppTheme.textMuted)
                    }
                    .padding(.top, 2)
                }
                .padding(22)
            }
        }
    }
}
