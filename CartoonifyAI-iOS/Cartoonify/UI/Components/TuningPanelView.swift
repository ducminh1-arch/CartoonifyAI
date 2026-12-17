import SwiftUI
import CartoonifyCore

public struct TuningPanelView: View {
    @Binding public var params: TuningParams
    public let styleId: String?
    public let diagnostics: CartoonifyDiagnostics?
    public let onUpdateParam: ((inout TuningParams) -> Void) -> Void
    public let onReset: () -> Void

    public init(
        params: Binding<TuningParams>,
        styleId: String?,
        diagnostics: CartoonifyDiagnostics?,
        onUpdateParam: @escaping ((inout TuningParams) -> Void) -> Void,
        onReset: @escaping () -> Void
    ) {
        self._params = params
        self.styleId = styleId
        self.diagnostics = diagnostics
        self.onUpdateParam = onUpdateParam
        self.onReset = onReset
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(AppTheme.accentCyan)
                    Text("Fine-Tune AI Controls & Mesh")
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundColor(.white)
                }

                Spacer()

                Button(action: onReset) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 11, weight: .bold))
                        Text("Reset")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.06))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Reset tuning parameters")
                .accessibilityHint("Restores caricature and style sliders to defaults")
            }

            // Face Detection & Alignment Diagnostics
            if let diagnostics {
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "faceid")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(AppTheme.accentCyan)
                        Text("Vision Face Mesh:")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Text(
                        diagnostics.detected
                            ? String(format: "✓ Active · Tilt %.1f°", diagnostics.angleDeg)
                            : "Default Anchors"
                    )
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundColor(AppTheme.accentNeonGreen)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(AppTheme.accentCyan.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(AppTheme.accentCyan.opacity(0.25), lineWidth: 1)
                )
            }

            // Sliders matching TuningParams & reference-web
            tuningSlider(
                title: "Head Bulge Scale (Caricature Warp)",
                value: Binding(
                    get: { params.warpFactor },
                    set: { val in onUpdateParam { $0.warpFactor = val } }
                ),
                range: 0.0...1.0,
                step: 0.05
            )

            tuningSlider(
                title: "Anime Big Eyes (Eye Magnify)",
                value: Binding(
                    get: { params.eyeMagnify },
                    set: { val in onUpdateParam { $0.eyeMagnify = val } }
                ),
                range: 0.0...0.8,
                step: 0.05
            )

            tuningSlider(
                title: "Chin & Body Pinch (Taper)",
                value: Binding(
                    get: { params.chinTaper },
                    set: { val in onUpdateParam { $0.chinTaper = val } }
                ),
                range: 0.0...0.8,
                step: 0.05
            )

            tuningSlider(
                title: "Ink Contours & Outlines",
                value: Binding(
                    get: { params.lineStrength },
                    set: { val in onUpdateParam { $0.lineStrength = val } }
                ),
                range: 0.1...1.5,
                step: 0.05
            )

            tuningSlider(
                title: "Color Vibrance & Saturation",
                value: Binding(
                    get: { params.saturation },
                    set: { val in onUpdateParam { $0.saturation = val } }
                ),
                range: 0.8...2.0,
                step: 0.05
            )

            tuningSlider(
                title: "Luminance & Brightness",
                value: Binding(
                    get: { params.brightness },
                    set: { val in onUpdateParam { $0.brightness = val } }
                ),
                range: 0.7...1.4,
                step: 0.05
            )

            Divider()
                .background(AppTheme.borderGlass)

            // Toggles
            VStack(spacing: 10) {
                Toggle(
                    "Auto Face Tilt Alignment (0° Eye Level)",
                    isOn: Binding(
                        get: { params.enableFaceAlign },
                        set: { val in onUpdateParam { $0.enableFaceAlign = val } }
                    )
                )
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .tint(AppTheme.accentCyan)

                Toggle(
                    "Show Face Mesh & Landmarks",
                    isOn: Binding(
                        get: { params.showLandmarks },
                        set: { val in onUpdateParam { $0.showLandmarks = val } }
                    )
                )
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .tint(AppTheme.accentNeonGreen)

                if styleId == "game_poster" {
                    Toggle(
                        "Show \"RIVIERA RUSH\" Game Poster Badge",
                        isOn: Binding(
                            get: { params.overlayPosterBadge },
                            set: { val in onUpdateParam { $0.overlayPosterBadge = val } }
                        )
                    )
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .tint(AppTheme.accentCyan)
                }

                if styleId == "action_figure" {
                    Toggle(
                        "Show Collector Blister Card Box",
                        isOn: Binding(
                            get: { params.overlayActionBox },
                            set: { val in onUpdateParam { $0.overlayActionBox = val } }
                        )
                    )
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .tint(AppTheme.accentCyan)
                }
            }
        }
        .padding(16)
        .background(AppTheme.bgGlass)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(AppTheme.borderGlass, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func tuningSlider(
        title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text("\(Int((value.wrappedValue * 100.0).rounded()))%")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(AppTheme.accentCyan)
            }
            Slider(value: value, in: range, step: step)
                .tint(AppTheme.accentCyan)
        }
    }
}
