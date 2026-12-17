import SwiftUI

public struct AppShellView: View {
    @StateObject private var viewModel = StudioViewModel()

    public init() {}

    public var body: some View {
        ZStack(alignment: .top) {
            AppTheme.bgPrimary.ignoresSafeArea()

            VStack(spacing: 0) {
                AppHeaderView(
                    isProUnlocked: viewModel.isProUnlocked,
                    onOpenProModal: { viewModel.isProModalPresented = true },
                    onLongPressDebug: { viewModel.isDebugViewPresented = true }
                )

                // Active Tab Screen
                Group {
                    switch viewModel.activeTab {
                    case .explore:
                        ExploreView(viewModel: viewModel)
                    case .studio:
                        StudioView(viewModel: viewModel)
                    case .creations:
                        CreationsView(viewModel: viewModel)
                    case .settings:
                        SettingsView(viewModel: viewModel)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Custom Bottom Tab Bar
                BottomNavBar(activeTab: $viewModel.activeTab)
            }

            // Toast Notification Banner
            if let toast = viewModel.toastMessage {
                ToastBannerView(message: toast)
                    .padding(.top, 64)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(50)
            }

            // Celebratory Confetti Overlay on Save
            ConfettiBurstView(trigger: viewModel.confettiTrigger)
                .ignoresSafeArea()
                .zIndex(60)
        }
        .animation(.easeOut(duration: 0.22), value: viewModel.toastMessage)
        .sheet(isPresented: $viewModel.isProModalPresented) {
            ProModalView(
                isProUnlocked: $viewModel.isProUnlocked,
                onRestorePurchases: { viewModel.restorePurchases() },
                onUnlockPro: { viewModel.unlockPro() }
            )
        }
        .sheet(isPresented: $viewModel.isDebugViewPresented) {
            NavigationView {
                Phase3RenderDebugView()
                    .navigationTitle("Phase 3 Debug")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Done") {
                                viewModel.isDebugViewPresented = false
                            }
                            .foregroundColor(AppTheme.accentCyan)
                        }
                    }
            }
            .navigationViewStyle(.stack)
            .preferredColorScheme(.dark)
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Top App Header

public struct AppHeaderView: View {
    public let isProUnlocked: Bool
    public let onOpenProModal: () -> Void
    public let onLongPressDebug: () -> Void

    public init(
        isProUnlocked: Bool = false,
        onOpenProModal: @escaping () -> Void,
        onLongPressDebug: @escaping () -> Void
    ) {
        self.isProUnlocked = isProUnlocked
        self.onOpenProModal = onOpenProModal
        self.onLongPressDebug = onLongPressDebug
    }

    public var body: some View {
        HStack {
            // Brand Logo + Title (Long-press opens Phase 3 Render Debug QA view)
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(AppTheme.brandGradient)
                        .frame(width: 34, height: 34)
                        .shadow(color: AppTheme.accentPurple.opacity(0.45), radius: 8, x: 0, y: 3)
                    Image(systemName: "sparkles")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                }

                Text("Cartoonify AI")
                    .font(.system(size: 19, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, AppTheme.accentCyan],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 0.7) {
                onLongPressDebug()
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Cartoonify AI")

            Spacer()

            HStack(spacing: 8) {
                // Offline AI Status Chip
                HStack(spacing: 5) {
                    Circle()
                        .fill(AppTheme.accentNeonGreen)
                        .frame(width: 7, height: 7)
                        .shadow(color: AppTheme.accentNeonGreen, radius: 4, x: 0, y: 0)
                    Text("OFFLINE AI")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(AppTheme.accentNeonGreen)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(AppTheme.accentNeonGreen.opacity(0.12))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(AppTheme.accentNeonGreen.opacity(0.3), lineWidth: 1)
                )

                // PRO Modal Trigger
                Button(action: onOpenProModal) {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 11, weight: .bold))
                        Text(isProUnlocked ? "PRO ✓" : "PRO")
                            .font(.system(size: 11, weight: .heavy))
                    }
                    .foregroundColor(isProUnlocked ? AppTheme.bgPrimary : .white)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5)
                    .background(
                        Group {
                            if isProUnlocked {
                                AppTheme.goldGradient
                            } else {
                                AppTheme.brandGradient
                            }
                        }
                    )
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isProUnlocked ? "Cartoonify PRO active" : "Upgrade to Cartoonify PRO")
                .accessibilityHint("Opens Cartoonify PRO subscription options")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(AppTheme.bgGlassHeavy.ignoresSafeArea(edges: .top))
        .overlay(
            Rectangle()
                .fill(AppTheme.borderGlass)
                .frame(height: 1),
            alignment: .bottom
        )
    }
}

// MARK: - Custom Bottom Tab Bar

public struct BottomNavBar: View {
    @Binding public var activeTab: AppTab

    public init(activeTab: Binding<AppTab>) {
        self._activeTab = activeTab
    }

    public var body: some View {
        HStack {
            ForEach(AppTab.allCases) { tab in
                let isActive = activeTab == tab
                Button {
                    activeTab = tab
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.systemImage)
                            .font(.system(size: 20, weight: isActive ? .bold : .regular))
                            .foregroundColor(isActive ? AppTheme.accentCyan : AppTheme.textMuted)
                            .offset(y: isActive ? -2 : 0)
                            .shadow(
                                color: isActive ? AppTheme.accentCyan.opacity(0.6) : .clear,
                                radius: 6,
                                x: 0,
                                y: 0
                            )

                        Text(tab.title)
                            .font(.system(size: 11, weight: isActive ? .bold : .semibold))
                            .foregroundColor(isActive ? .white : AppTheme.textMuted)

                        Circle()
                            .fill(isActive ? AppTheme.accentCyan : Color.clear)
                            .frame(width: 4, height: 4)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityHint("Switches to the \(tab.title) tab")
                .accessibilityAddTraits(isActive ? [.isSelected] : [])
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 6)
        .padding(.bottom, 6)
        .background(AppTheme.bgGlassHeavy.ignoresSafeArea(edges: .bottom))
        .overlay(
            Rectangle()
                .fill(AppTheme.borderGlass)
                .frame(height: 1),
            alignment: .top
        )
    }
}

// MARK: - Toast Notification Pill

private struct ToastBannerView: View {
    let message: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(AppTheme.accentCyan)
            Text(message)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(AppTheme.bgGlassHeavy)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(AppTheme.accentCyan, lineWidth: 1)
        )
        .shadow(color: AppTheme.accentCyan.opacity(0.35), radius: 12, x: 0, y: 4)
        .padding(.horizontal, 20)
    }
}
