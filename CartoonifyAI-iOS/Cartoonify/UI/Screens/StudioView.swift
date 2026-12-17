import SwiftUI
import CartoonifyCore

public struct StudioView: View {
    @ObservedObject public var viewModel: StudioViewModel

    public init(viewModel: StudioViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                quickActionsBar

                if let errorMsg = viewModel.errorMessage {
                    errorBanner(message: errorMsg)
                }

                // Main Before/After Comparison Canvas + Processing Overlay
                ZStack {
                    SplitSliderView(
                        originalImage: viewModel.sourceImage,
                        processedImage: viewModel.processedImage,
                        isTransformed: viewModel.isTransformed,
                        comparisonMode: $viewModel.comparisonMode,
                        splitPosition: $viewModel.splitPosition,
                        showLandmarks: viewModel.tuningParams.showLandmarks,
                        landmarks: viewModel.landmarks,
                        workingImageSize: workingPixelSize,
                        onRevertToOriginal: { viewModel.revertToOriginal() }
                    )

                    if viewModel.isProcessing {
                        processingOverlay
                    }
                }
                .padding(.horizontal, 16)

                // Demo Sample Portraits Bar
                SamplePortraitsBar(
                    selectedPortraitId: viewModel.selectedPortraitId,
                    selectedPortraitTitle: viewModel.selectedPortraitTitle,
                    onSelectSample: { sample in
                        viewModel.selectSamplePortrait(sample)
                    }
                )

                // Style Selector Header + Carousel (11 Styles)
                HStack(spacing: 6) {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppTheme.accentCyan)
                    Text("CHOOSE CARTOON STYLE:")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundColor(AppTheme.textMuted)
                }
                .padding(.horizontal, 16)

                StyleSelectorView(
                    currentStyleId: viewModel.selectedStyle?.id,
                    onSelectStyle: { style in
                        viewModel.selectStyle(style)
                    }
                )

                // Background Template Selector (8 Templates)
                if viewModel.isTransformed {
                    BackgroundSelectorView(
                        currentTemplateId: viewModel.selectedBackground.id,
                        onSelectTemplate: { template in
                            viewModel.selectBackground(template)
                        }
                    )
                }

                // Collapsible Tuning & Landmarks Panel
                if viewModel.isTransformed {
                    VStack(spacing: 10) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                viewModel.isTuningExpanded.toggle()
                            }
                        } label: {
                            HStack {
                                HStack(spacing: 8) {
                                    Image(systemName: "slider.horizontal.3")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(AppTheme.accentCyan)
                                    Text("Adjust Caricature & Face Warp")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                Spacer()
                                Image(systemName: viewModel.isTuningExpanded ? "chevron.up" : "chevron.down")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(AppTheme.bgGlass)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(AppTheme.borderGlass, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)

                        if viewModel.isTuningExpanded {
                            TuningPanelView(
                                params: $viewModel.tuningParams,
                                styleId: viewModel.selectedStyle?.id,
                                diagnostics: viewModel.diagnostics,
                                onUpdateParam: { transform in
                                    viewModel.updateTuning(transform)
                                },
                                onReset: {
                                    viewModel.resetTuningParams()
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }

                // Export Actions: Share & Save to Photo Library
                exportActionButtons
                    .padding(.horizontal, 16)
                    .padding(.bottom, 18)
            }
            .padding(.top, 8)
        }
        .sheet(isPresented: $viewModel.isPhotoPickerPresented) {
            PhotoPicker { picked in
                viewModel.handlePickedPhoto(picked)
            }
        }
        .fullScreenCover(isPresented: $viewModel.isCameraPresented) {
            CameraSheetView(
                onCapturePhoto: { captured in
                    viewModel.handleCapturedPhoto(captured)
                },
                onFallbackPickLibrary: {
                    viewModel.isPhotoPickerPresented = true
                }
            )
        }
        .sheet(isPresented: $viewModel.isSharePresented) {
            if let shareImg = viewModel.shareImage {
                ShareSheet(activityItems: [shareImg])
            }
        }
    }

    // MARK: - Subviews

    private var quickActionsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                quickActionPill(
                    title: "Upload Photo",
                    systemImage: "square.and.arrow.up",
                    highlighted: false
                ) {
                    viewModel.isPhotoPickerPresented = true
                }

                quickActionPill(
                    title: "Camera",
                    systemImage: "camera.fill",
                    highlighted: false
                ) {
                    viewModel.isCameraPresented = true
                }

                if viewModel.isTransformed {
                    quickActionPill(
                        title: "Original Photo",
                        systemImage: "arrow.uturn.backward",
                        highlighted: true
                    ) {
                        viewModel.revertToOriginal()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 2)
        }
    }

    @ViewBuilder
    private func quickActionPill(
        title: String,
        systemImage: String,
        highlighted: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: systemImage)
                    .font(.system(size: 13, weight: .bold))
                Text(title)
                    .font(.system(size: 13, weight: .bold))
            }
            .foregroundColor(highlighted ? AppTheme.accentCyan : .white)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.08))
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(
                        highlighted ? AppTheme.accentCyan.opacity(0.45) : AppTheme.borderGlass,
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(0.35), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(Color(hex: 0xFF4E50))
            Text(message)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                viewModel.dismissError()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(AppTheme.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(hex: 0xFF4E50, alpha: 0.16))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color(hex: 0xFF4E50, alpha: 0.4), lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private var processingOverlay: some View {
        ZStack {
            Color(hex: 0x0A0C14, alpha: 0.85)

            VStack(spacing: 12) {
                ProgressView()
                    .scaleEffect(1.3)
                    .tint(AppTheme.accentCyan)

                Text(viewModel.progressMessage.isEmpty ? "✨ Cartoonifying portrait..." : viewModel.progressMessage)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                ProgressView(value: Double(viewModel.progressPercent), total: 100.0)
                    .tint(AppTheme.accentCyan)
                    .frame(width: 210)

                Text("\(viewModel.progressPercent)% — 100% Offline on device")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(AppTheme.textSecondary)
            }
            .padding(24)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var exportActionButtons: some View {
        VStack(spacing: 10) {
            Button {
                viewModel.prepareShare()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16, weight: .bold))
                    Text("Share")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppTheme.shareGradient)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: AppTheme.accentPurple.opacity(0.35), radius: 10, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isProcessing || viewModel.activeDisplayImage == nil)
            .opacity(viewModel.isProcessing ? 0.6 : 1.0)
            .accessibilityLabel("Share portrait")
            .accessibilityHint("Opens iOS share sheet for the current portrait")

            Button {
                viewModel.saveToPhotosAndCreations()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.down.to.line")
                        .font(.system(size: 16, weight: .bold))
                    Text("Save to Photo Library")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppTheme.saveGradient)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: AppTheme.accentPurple.opacity(0.4), radius: 10, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isProcessing || viewModel.activeDisplayImage == nil)
            .opacity(viewModel.isProcessing ? 0.6 : 1.0)
            .accessibilityLabel("Save to Photo Library")
            .accessibilityHint("Saves the portrait to Photos and your Creations gallery")
        }
    }

    private var workingPixelSize: CGSize {
        if let cg = (viewModel.workingSourceImage ?? viewModel.sourceImage)?.cgImage {
            return CGSize(width: cg.width, height: cg.height)
        }
        return (viewModel.workingSourceImage ?? viewModel.sourceImage)?.size ?? .zero
    }
}
