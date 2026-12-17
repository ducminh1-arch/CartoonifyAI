import SwiftUI

public struct SettingsView: View {
    @ObservedObject public var viewModel: StudioViewModel
    @State private var showClearConfirm: Bool = false
    @State private var infoSheetContent: InfoDocument?

    private struct InfoDocument: Identifiable {
        let id = UUID()
        let title: String
        let body: String
    }

    public init(viewModel: StudioViewModel) {
        self.viewModel = viewModel
    }

    private var appVersionLabel: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "v\(version) (\(build))"
    }

    private var formattedDiskUsage: String {
        let bytes = viewModel.creationsDiskUsageBytes()
        return ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file)
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Settings & AI Diagnostics")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text("On-device offline AI pipeline, storage & preferences")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .padding(.top, 12)

                // 1. Subscription & Support Section
                subscriptionSection

                // 2. AI & Processing Section
                aiAndProcessingSection

                // 3. Storage Section
                storageSection

                // 4. On-Device Engine & Bundled Models
                diagnosticsSection

                // 5. Developer / QA
                developerSection

                // 100% Privacy Guarantee Card
                privacyBanner
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .alert("Clear All Saved Creations?", isPresented: $showClearConfirm) {
            Button("Clear All", role: .destructive) {
                viewModel.clearAllCreations()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all \(viewModel.creations.count) locally saved portraits from your Creations library.")
        }
        .sheet(item: $infoSheetContent) { doc in
            NavigationView {
                ScrollView {
                    Text(doc.body)
                        .font(.system(size: 14))
                        .foregroundColor(AppTheme.textSecondary)
                        .padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(AppTheme.bgPrimary.ignoresSafeArea())
                .navigationTitle(doc.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") {
                            infoSheetContent = nil
                        }
                        .foregroundColor(AppTheme.accentCyan)
                    }
                }
            }
            .navigationViewStyle(.stack)
            .preferredColorScheme(.dark)
        }
    }

    // MARK: - Sections

    private var subscriptionSection: some View {
        SettingsCard(title: "SUBSCRIPTION & SUPPORT") {
            // PRO Status Banner
            Button {
                viewModel.isProModalPresented = true
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(viewModel.isProUnlocked ? AppTheme.goldGradient : AppTheme.brandGradient)
                            .frame(width: 40, height: 40)
                        Image(systemName: "crown.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(viewModel.isProUnlocked ? AppTheme.bgPrimary : .white)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(viewModel.isProUnlocked ? "Cartoonify PRO Active" : "Upgrade to Cartoonify PRO")
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundColor(.white)
                        Text(viewModel.isProUnlocked ? "All 11+ styles & HD exports unlocked" : "Unlock 2K Ultra export & all PRO styles")
                            .font(.system(size: 11))
                            .foregroundColor(AppTheme.textSecondary)
                    }

                    Spacer()

                    Text(viewModel.isProUnlocked ? "ACTIVE" : "PRO")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(AppTheme.bgPrimary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(viewModel.isProUnlocked ? AppTheme.accentNeonGreen : AppTheme.accentGold)
                        .clipShape(Capsule())
                }
                .padding(12)
                .background(AppTheme.bgTertiary)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)

            Button {
                viewModel.restorePurchases()
            } label: {
                settingsRow(icon: "arrow.clockwise.circle", iconColor: AppTheme.accentCyan, title: "Restore Purchases", trailing: nil)
            }
            .buttonStyle(.plain)

            Divider().background(AppTheme.borderGlass)

            Button {
                infoSheetContent = InfoDocument(
                    title: "Privacy Policy",
                    body: "Cartoonify AI processes all portraits 100% locally on your device using Apple Vision and ONNX Runtime / Core ML.\n\nNo photos, facial landmarks, or generated artworks are ever uploaded to external servers or cloud storage. Saved creations reside exclusively inside your device's local app sandbox unless you explicitly choose to Save to Photos or Share."
                )
            } label: {
                settingsRow(icon: "hand.raised.fill", iconColor: AppTheme.accentNeonGreen, title: "Privacy Policy", trailing: "100% Offline")
            }
            .buttonStyle(.plain)

            Divider().background(AppTheme.borderGlass)

            Button {
                infoSheetContent = InfoDocument(
                    title: "Terms of Use",
                    body: "Cartoonify AI is provided for personal creative portrait styling on iOS.\n\nAll neural networks (AnimeGANv2 Hayao, Paprika, Shinkai) and procedural shaders execute on-device. Subscriptions renew automatically unless cancelled at least 24 hours before the end of the billing period."
                )
            } label: {
                settingsRow(icon: "doc.text", iconColor: AppTheme.textSecondary, title: "Terms of Use", trailing: nil)
            }
            .buttonStyle(.plain)

            Divider().background(AppTheme.borderGlass)

            settingsRow(icon: "info.circle", iconColor: AppTheme.accentBlue, title: "App Version", trailing: appVersionLabel)
        }
    }

    private var aiAndProcessingSection: some View {
        SettingsCard(title: "AI & PROCESSING") {
            Toggle(isOn: $viewModel.useCoreML) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Core ML Acceleration")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Use Apple Neural Engine execution provider when supported")
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .tint(AppTheme.accentCyan)

            Divider().background(AppTheme.borderGlass)

            Toggle(
                isOn: Binding(
                    get: { viewModel.defaultFaceAlign },
                    set: { viewModel.setDefaultFaceAlign($0) }
                )
            ) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Default Face Tilt Alignment")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Automatically level eyes to 0° before style transfer")
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .tint(AppTheme.accentCyan)

            Divider().background(AppTheme.borderGlass)

            Toggle(
                isOn: Binding(
                    get: { viewModel.defaultShowLandmarks },
                    set: { viewModel.setDefaultShowLandmarks($0) }
                )
            ) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Default Face Landmarks Overlay")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Show facial bounding box and mesh points on Studio canvas")
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .tint(AppTheme.accentNeonGreen)

            Divider().background(AppTheme.borderGlass)

            VStack(alignment: .leading, spacing: 8) {
                Text("Default Export Quality & Resolution")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)

                HStack(spacing: 8) {
                    ForEach(ExportResolution.allCases) { res in
                        let active = viewModel.exportResolution == res
                        Button {
                            viewModel.exportResolution = res
                            viewModel.showToast("Export resolution set to \(res.label)")
                        } label: {
                            Text(res.label)
                                .font(.system(size: 12, weight: .heavy))
                                .foregroundColor(active ? AppTheme.bgPrimary : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    Group {
                                        if active {
                                            AppTheme.cyanBlueGradient
                                        } else {
                                            AppTheme.bgTertiary
                                        }
                                    }
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(AppTheme.borderGlass, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var storageSection: some View {
        SettingsCard(title: "STORAGE") {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Saved Creations")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text("\(viewModel.creations.count) items · \(formattedDiskUsage) on disk")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "internaldrive")
                    .font(.system(size: 18))
                    .foregroundColor(AppTheme.accentCyan)
            }

            Button {
                showClearConfirm = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "trash")
                    Text("Clear Saved Creations")
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color(hex: 0xFF4E50))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(Color(hex: 0xFF4E50, alpha: 0.14))
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .stroke(Color(hex: 0xFF4E50, alpha: 0.35), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .disabled(viewModel.creations.isEmpty)
            .opacity(viewModel.creations.isEmpty ? 0.45 : 1.0)
        }
    }

    private var diagnosticsSection: some View {
        SettingsCard(title: "ON-DEVICE ENGINE & MODELS") {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(AppTheme.accentNeonGreen.opacity(0.15))
                        .frame(width: 38, height: 38)
                    Image(systemName: "cpu")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(AppTheme.accentNeonGreen)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("On-Device AI Inference Engine")
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundColor(.white)
                    Text("● Active & 100% Offline (0 Server Calls)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(AppTheme.accentNeonGreen)
                }
            }

            VStack(spacing: 8) {
                modelRow(name: "AnimeGANv2 Hayao", file: "AnimeGANv2_Hayao.onnx", size: "8.6 MB")
                modelRow(name: "AnimeGANv2 Paprika", file: "AnimeGANv2_Paprika.onnx", size: "8.6 MB")
                modelRow(name: "AnimeGANv2 Shinkai", file: "AnimeGANv2_Shinkai.onnx", size: "8.6 MB")
            }
        }
    }

    private var developerSection: some View {
        SettingsCard(title: "DEVELOPER & QA") {
            Button {
                viewModel.isDebugViewPresented = true
            } label: {
                HStack {
                    Image(systemName: "ladybug.fill")
                        .foregroundColor(AppTheme.accentCyan)
                    Text("Open Phase 3 Render Debug View")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var privacyBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 26))
                .foregroundColor(AppTheme.accentPink)
            VStack(alignment: .leading, spacing: 2) {
                Text("100% Privacy Guarantee")
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundColor(.white)
                Text("Your photos never leave your device. All style transformations run locally.")
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.accentPurple.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.accentPurple.opacity(0.3), lineWidth: 1)
        )
    }

    // MARK: - Helpers

    private func settingsRow(icon: String, iconColor: Color, title: String, trailing: String?) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(iconColor)
                .frame(width: 22)
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppTheme.textSecondary)
            } else {
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(AppTheme.textMuted)
            }
        }
        .padding(.vertical, 2)
    }

    private func modelRow(name: String, file: String, size: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                Text(file)
                    .font(.system(size: 10))
                    .foregroundColor(AppTheme.textSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(size)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(AppTheme.accentCyan)
                Text("● Bundled")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(AppTheme.accentNeonGreen)
            }
        }
        .padding(10)
        .background(AppTheme.bgTertiary)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

private struct SettingsCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 11, weight: .heavy))
                .foregroundColor(AppTheme.textMuted)

            VStack(alignment: .leading, spacing: 12) {
                content()
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.bgGlass)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppTheme.borderGlass, lineWidth: 1)
            )
        }
    }
}
