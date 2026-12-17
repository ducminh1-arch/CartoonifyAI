import SwiftUI
import CartoonifyCore

// MARK: - Explore Placeholder (Phase 5)

public struct ExplorePlaceholderView: View {
    @ObservedObject public var viewModel: StudioViewModel

    public init(viewModel: StudioViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Explore Styles")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text("Tap any curated look to open it directly in Studio.")
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(SamplePortraits.all) { sample in
                        Button {
                            viewModel.selectSamplePortrait(sample)
                            viewModel.activeTab = .studio
                            if let style = Styles.find(id: sample.defaultStyleId) {
                                viewModel.selectStyle(style)
                            }
                        } label: {
                            ZStack(alignment: .bottomLeading) {
                                if let img = ImageUtils.loadSampleImage(fileName: sample.resultFileName) {
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 220)
                                        .clipped()
                                } else {
                                    AppTheme.bgTertiary.frame(height: 220)
                                }

                                LinearGradient(
                                    colors: [.clear, Color(hex: 0x0A0C14, alpha: 0.92)],
                                    startPoint: .center,
                                    endPoint: .bottom
                                )

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(sample.featuredBadge.uppercased())
                                        .font(.system(size: 9, weight: .black))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(AppTheme.brandGradient)
                                        .clipShape(Capsule())
                                    Text(sample.title)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.white)
                                        .lineLimit(2)
                                }
                                .padding(10)
                            }
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(AppTheme.borderGlass, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
    }
}

// MARK: - Creations Placeholder (Phase 5, backed by CreationsStore)

public struct CreationsPlaceholderView: View {
    @ObservedObject public var viewModel: StudioViewModel

    public init(viewModel: StudioViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("My Creations")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        Text("\(viewModel.creations.count) saved offline on device")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)

                if viewModel.creations.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 40))
                            .foregroundColor(AppTheme.accentCyan)
                        Text("No Saved Creations Yet")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                        Text("Cartoonify a portrait in Studio and tap Save to Photo Library to store it here.")
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)

                        Button {
                            viewModel.activeTab = .studio
                        } label: {
                            Text("Open Studio")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(AppTheme.bgPrimary)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(AppTheme.cyanBlueGradient)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 52)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ForEach(viewModel.creations) { item in
                            VStack(alignment: .leading, spacing: 6) {
                                ZStack(alignment: .topTrailing) {
                                    if let img = viewModel.loadResultImage(for: item) {
                                        Image(uiImage: img)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(height: 190)
                                            .clipped()
                                    } else {
                                        AppTheme.bgTertiary.frame(height: 190)
                                    }

                                    Button {
                                        viewModel.deleteCreation(id: item.id)
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(.white)
                                            .padding(7)
                                            .background(Color.black.opacity(0.65))
                                            .clipShape(Circle())
                                    }
                                    .buttonStyle(.plain)
                                    .padding(8)
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .onTapGesture {
                                    viewModel.loadCreationIntoStudio(item)
                                }

                                Text(Styles.find(id: item.styleId)?.name ?? item.styleId)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                            }
                            .padding(8)
                            .background(AppTheme.bgGlass)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(AppTheme.borderGlass, lineWidth: 1)
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
        }
    }
}

// MARK: - Settings Placeholder (Phase 5 + Phase 3 QA Debug Access)

public struct SettingsPlaceholderView: View {
    @ObservedObject public var viewModel: StudioViewModel

    public init(viewModel: StudioViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Settings")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.top, 12)

                VStack(spacing: 12) {
                    Toggle("Core ML Acceleration (Experimental)", isOn: $viewModel.useCoreML)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .tint(AppTheme.accentCyan)

                    Divider().background(AppTheme.borderGlass)

                    Toggle(
                        "Show Face Landmarks Overlay",
                        isOn: Binding(
                            get: { viewModel.tuningParams.showLandmarks },
                            set: { viewModel.setShowLandmarks($0) }
                        )
                    )
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .tint(AppTheme.accentNeonGreen)
                }
                .padding(16)
                .background(AppTheme.bgGlass)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(AppTheme.borderGlass, lineWidth: 1)
                )

                // QA Debug Entry to Phase3RenderDebugView
                VStack(alignment: .leading, spacing: 10) {
                    Text("DEVELOPER & QA")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundColor(AppTheme.textMuted)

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
                        .padding(14)
                        .background(AppTheme.bgGlass)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(AppTheme.borderGlass, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }

                Text("Full Settings, Export Quality & Model Diagnostics coming in Phase 5.")
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textMuted)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
    }
}
