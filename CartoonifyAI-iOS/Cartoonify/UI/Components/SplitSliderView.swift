import SwiftUI
import CartoonifyCore

public struct SplitSliderView: View {
    public let originalImage: UIImage?
    public let processedImage: UIImage?
    public let isTransformed: Bool
    @Binding public var comparisonMode: ComparisonMode
    @Binding public var splitPosition: Double
    public let showLandmarks: Bool
    public let landmarks: FaceLandmarks?
    public let workingImageSize: CGSize
    public let onRevertToOriginal: () -> Void

    @State private var isPeekingOriginal: Bool = false
    @State private var pipOffset: CGSize = .zero
    @GestureState private var pipDragOffset: CGSize = .zero

    public init(
        originalImage: UIImage?,
        processedImage: UIImage?,
        isTransformed: Bool,
        comparisonMode: Binding<ComparisonMode>,
        splitPosition: Binding<Double>,
        showLandmarks: Bool,
        landmarks: FaceLandmarks?,
        workingImageSize: CGSize,
        onRevertToOriginal: @escaping () -> Void
    ) {
        self.originalImage = originalImage
        self.processedImage = processedImage
        self.isTransformed = isTransformed
        self._comparisonMode = comparisonMode
        self._splitPosition = splitPosition
        self.showLandmarks = showLandmarks
        self.landmarks = landmarks
        self.workingImageSize = workingImageSize
        self.onRevertToOriginal = onRevertToOriginal
    }

    public var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height

            ZStack {
                AppTheme.bgTertiary

                if !isTransformed || processedImage == nil {
                    untransformedCanvas(width: width, height: height)
                } else {
                    transformedCanvas(width: width, height: height)
                }

                if showLandmarks, let landmarks, landmarks.detected {
                    FaceLandmarkOverlayView(
                        landmarks: landmarks,
                        sourceImageSize: resolvedSourceSize(fallback: CGSize(width: width, height: height))
                    )
                    .allowsHitTesting(false)
                }
            }
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(AppTheme.borderGlassBright, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.55), radius: 20, x: 0, y: 10)
        }
        .aspectRatio(0.78, contentMode: .fit)
    }

    // MARK: - Untransformed Original View

    @ViewBuilder
    private func untransformedCanvas(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            if let orig = originalImage {
                Image(uiImage: orig)
                    .resizable()
                    .scaledToFill()
                    .frame(width: width, height: height)
                    .clipped()
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 32))
                        .foregroundColor(AppTheme.textMuted)
                    Text("Select a portrait or upload a photo")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }

            VStack {
                HStack {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(AppTheme.accentCyan)
                            .frame(width: 8, height: 8)
                        Text("ORIGINAL PHOTO")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color(hex: 0x0A0C14, alpha: 0.78))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )

                    Spacer()
                }
                .padding(14)

                Spacer()

                Text("✨ Select a style below to cartoonify")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(hex: 0x0A0C14, alpha: 0.84))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(AppTheme.accentCyan.opacity(0.35), lineWidth: 1)
                    )
                    .padding(16)
            }
        }
    }

    // MARK: - Transformed Comparison Canvas

    @ViewBuilder
    private func transformedCanvas(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            applyComparisonGestures(
                to: ZStack {
                    // Base Cartoonized Layer (or peek Original in Cartoon mode)
                    if comparisonMode == .cartoon, isPeekingOriginal, let orig = originalImage {
                        Image(uiImage: orig)
                            .resizable()
                            .scaledToFill()
                            .frame(width: width, height: height)
                            .clipped()
                    } else if let proc = processedImage {
                        Image(uiImage: proc)
                            .resizable()
                            .scaledToFill()
                            .frame(width: width, height: height)
                            .clipped()
                    }

                    // Mode 1: Split Wipe
                    if comparisonMode == .split {
                        splitLayer(width: width, height: height)
                    }

                    // Mode 2: Full Cartoon (Press & hold to peek Original)
                    if comparisonMode == .cartoon {
                        cartoonModeOverlay
                    }

                    // Mode 3: Picture-in-Picture Draggable Thumbnail
                    if comparisonMode == .pip {
                        pipLayer(canvasWidth: width, canvasHeight: height)
                    }
                }
                .contentShape(Rectangle()),
                width: width
            )

            // Top Floating Mode Switcher & Revert Button (above gestures so taps always win)
            VStack {
                topControlsBar
                Spacer()
            }
        }
    }

    @ViewBuilder
    private func applyComparisonGestures<Content: View>(to content: Content, width: CGFloat) -> some View {
        switch comparisonMode {
        case .split:
            content.gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let clamped = min(max(value.location.x / max(width, 1), 0.02), 0.98)
                        splitPosition = clamped
                    }
            )
        case .cartoon:
            content.gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPeekingOriginal {
                            isPeekingOriginal = true
                        }
                    }
                    .onEnded { _ in
                        isPeekingOriginal = false
                    }
            )
        case .pip:
            content
        }
    }

    @ViewBuilder
    private func splitLayer(width: CGFloat, height: CGFloat) -> some View {
        let dividerX = width * CGFloat(splitPosition)

        if let orig = originalImage {
            Image(uiImage: orig)
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipped()
                .mask(
                    HStack(spacing: 0) {
                        Rectangle()
                            .frame(width: max(0, dividerX))
                        Spacer(minLength: 0)
                    }
                )
        }

        // BEFORE / CARTOON labels
        VStack {
            HStack {
                if splitPosition > 0.14 {
                    Text("BEFORE")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.72))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(Color.white.opacity(0.18), lineWidth: 1)
                        )
                }

                Spacer()

                if splitPosition < 0.86 {
                    Text("CARTOON")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(AppTheme.bgPrimary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(AppTheme.accentCyan.opacity(0.92))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .shadow(color: AppTheme.accentCyan.opacity(0.45), radius: 6, x: 0, y: 2)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 52)

            Spacer()
        }

        // Vertical Divider Line & Handle Pill
        ZStack {
            Rectangle()
                .fill(Color.white)
                .frame(width: 2, height: height)
                .shadow(color: .black.opacity(0.6), radius: 4, x: 0, y: 0)

            Circle()
                .fill(Color.white)
                .frame(width: 36, height: 36)
                .shadow(color: .black.opacity(0.45), radius: 6, x: 0, y: 2)
                .overlay(
                    Image(systemName: "arrow.left.and.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(AppTheme.bgSecondary)
                )
        }
        .position(x: dividerX, y: height / 2.0)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Before and after split divider")
        .accessibilityValue("\(Int((splitPosition * 100.0).rounded())) percent")
        .accessibilityHint("Drag left or right to compare original and cartoonized portrait")
    }

    private var cartoonModeOverlay: some View {
        VStack {
            Spacer()
            HStack {
                Text(isPeekingOriginal ? "HOLDING: ORIGINAL" : "Hold to peek original")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white.opacity(0.88))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Color.black.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                Spacer()

                Text(isPeekingOriginal ? "ORIGINAL" : "✨ 100% CARTOON")
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundColor(AppTheme.bgPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(AppTheme.cyanBlueGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .shadow(color: AppTheme.accentCyan.opacity(0.4), radius: 8, x: 0, y: 2)
            }
            .padding(14)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func pipLayer(canvasWidth: CGFloat, canvasHeight: CGFloat) -> some View {
        let pipW: CGFloat = 84
        let pipH: CGFloat = 112
        let margin: CGFloat = 16

        let maxShiftX = max(0, canvasWidth - pipW - margin * 2)
        let maxShiftY = max(0, canvasHeight - pipH - margin * 2 - 44)

        let rawX = pipOffset.width + pipDragOffset.width
        let rawY = pipOffset.height + pipDragOffset.height
        let clampedX = min(max(rawX, -maxShiftX), 0)
        let clampedY = min(max(rawY, -maxShiftY), 0)

        VStack {
            Spacer()
            HStack {
                Spacer()
                ZStack(alignment: .bottom) {
                    if let orig = originalImage {
                        Image(uiImage: orig)
                            .resizable()
                            .scaledToFill()
                            .frame(width: pipW, height: pipH)
                            .clipped()
                    } else {
                        Color.black
                    }

                    Text("ORIGINAL")
                        .font(.system(size: 9, weight: .bold))
                        .tracking(0.5)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.75))
                }
                .frame(width: pipW, height: pipH)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white, lineWidth: 2.5)
                )
                .shadow(color: .black.opacity(0.65), radius: 12, x: 0, y: 6)
                .overlay(
                    Image(systemName: "arrow.turn.down.right")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.8), radius: 3, x: 0, y: 1)
                        .offset(x: -18, y: -18),
                    alignment: .topLeading
                )
                .offset(x: clampedX, y: clampedY)
                .gesture(
                    DragGesture()
                        .updating($pipDragOffset) { value, state, _ in
                            state = value.translation
                        }
                        .onEnded { value in
                            let newX = min(max(pipOffset.width + value.translation.width, -maxShiftX), 0)
                            let newY = min(max(pipOffset.height + value.translation.height, -maxShiftY), 0)
                            pipOffset = CGSize(width: newX, height: newY)
                        }
                )
            }
            .padding(margin)
        }
    }

    private var topControlsBar: some View {
        HStack {
            HStack(spacing: 4) {
                ForEach(ComparisonMode.allCases) { mode in
                    let isActive = comparisonMode == mode
                    Button {
                        comparisonMode = mode
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: mode.systemImage)
                                .font(.system(size: 11, weight: .bold))
                            Text(mode.title)
                                .font(.system(size: 11, weight: .bold))
                        }
                        .foregroundColor(isActive ? AppTheme.bgPrimary : .white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(isActive ? AppTheme.accentCyan : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(mode.title) comparison mode")
                    .accessibilityAddTraits(isActive ? [.isSelected] : [])
                }
            }
            .padding(3)
            .background(Color(hex: 0x0A0C14, alpha: 0.82))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )

            Spacer()

            Button(action: onRevertToOriginal) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(AppTheme.accentCyan)
                    Text("Original")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(Color(hex: 0x0A0C14, alpha: 0.82))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Revert to original photo")
            .accessibilityHint("Hides cartoon effect and displays your original photo")
        }
        .padding(12)
    }

    private func resolvedSourceSize(fallback: CGSize) -> CGSize {
        if workingImageSize.width > 0 && workingImageSize.height > 0 {
            return workingImageSize
        }
        if let cg = originalImage?.cgImage {
            return CGSize(width: cg.width, height: cg.height)
        }
        if let size = originalImage?.size, size.width > 0 && size.height > 0 {
            return size
        }
        return fallback
    }
}

// MARK: - Face Landmark Visualizer Overlay

public struct FaceLandmarkOverlayView: View {
    public let landmarks: FaceLandmarks
    public let sourceImageSize: CGSize

    public init(landmarks: FaceLandmarks, sourceImageSize: CGSize) {
        self.landmarks = landmarks
        self.sourceImageSize = sourceImageSize
    }

    public var body: some View {
        Canvas { context, size in
            guard sourceImageSize.width > 0, sourceImageSize.height > 0 else { return }

            // Match .scaledToFill() projection from source pixel coordinates to canvas coordinates
            let scale = max(size.width / sourceImageSize.width, size.height / sourceImageSize.height)
            let drawnW = sourceImageSize.width * scale
            let drawnH = sourceImageSize.height * scale
            let offsetX = (size.width - drawnW) / 2.0
            let offsetY = (size.height - drawnH) / 2.0

            func mapPoint(_ pt: Point2D) -> CGPoint {
                CGPoint(x: offsetX + CGFloat(pt.x) * scale, y: offsetY + CGFloat(pt.y) * scale)
            }

            let box = CGRect(
                x: offsetX + CGFloat(landmarks.boundingBox.x) * scale,
                y: offsetY + CGFloat(landmarks.boundingBox.y) * scale,
                width: CGFloat(landmarks.boundingBox.width) * scale,
                height: CGFloat(landmarks.boundingBox.height) * scale
            )

            // 1. Dashed cyan bounding box
            var boxPath = Path()
            boxPath.addRect(box)
            context.stroke(
                boxPath,
                with: .color(AppTheme.accentCyan),
                style: StrokeStyle(lineWidth: 2, dash: [6, 4])
            )

            // 2. Neon green corner accents
            let cornerLen: CGFloat = 14
            var corners = Path()
            // Top-left
            corners.move(to: CGPoint(x: box.minX, y: box.minY + cornerLen))
            corners.addLine(to: CGPoint(x: box.minX, y: box.minY))
            corners.addLine(to: CGPoint(x: box.minX + cornerLen, y: box.minY))
            // Top-right
            corners.move(to: CGPoint(x: box.maxX - cornerLen, y: box.minY))
            corners.addLine(to: CGPoint(x: box.maxX, y: box.minY))
            corners.addLine(to: CGPoint(x: box.maxX, y: box.minY + cornerLen))
            // Bottom-left
            corners.move(to: CGPoint(x: box.minX, y: box.maxY - cornerLen))
            corners.addLine(to: CGPoint(x: box.minX, y: box.maxY))
            corners.addLine(to: CGPoint(x: box.minX + cornerLen, y: box.maxY))
            // Bottom-right
            corners.move(to: CGPoint(x: box.maxX - cornerLen, y: box.maxY))
            corners.addLine(to: CGPoint(x: box.maxX, y: box.maxY))
            corners.addLine(to: CGPoint(x: box.maxX, y: box.maxY - cornerLen))
            context.stroke(corners, with: .color(AppTheme.accentNeonGreen), lineWidth: 3)

            // 3. Eye alignment axis line
            let leftEyePt = mapPoint(landmarks.leftEye)
            let rightEyePt = mapPoint(landmarks.rightEye)
            var eyeAxis = Path()
            eyeAxis.move(to: CGPoint(x: leftEyePt.x - 18, y: leftEyePt.y))
            eyeAxis.addLine(to: CGPoint(x: rightEyePt.x + 18, y: rightEyePt.y))
            context.stroke(
                eyeAxis,
                with: .color(AppTheme.accentPink),
                style: StrokeStyle(lineWidth: 2, dash: [4, 4])
            )

            // 4. Contour lines connecting key landmarks
            let nosePt = mapPoint(landmarks.noseTip)
            let mouthPt = mapPoint(landmarks.mouthCenter)
            let chinPt = mapPoint(landmarks.chin)
            let foreheadPt = mapPoint(landmarks.forehead)

            var meshLines = Path()
            meshLines.move(to: foreheadPt)
            meshLines.addLine(to: leftEyePt)
            meshLines.addLine(to: nosePt)
            meshLines.addLine(to: rightEyePt)
            meshLines.addLine(to: foreheadPt)
            meshLines.move(to: nosePt)
            meshLines.addLine(to: mouthPt)
            meshLines.addLine(to: chinPt)
            context.stroke(meshLines, with: .color(AppTheme.accentCyan.opacity(0.35)), lineWidth: 1)

            // 5. Key landmark points with outer glow
            let points: [(CGPoint, Color)] = [
                (leftEyePt, AppTheme.accentCyan),
                (rightEyePt, AppTheme.accentCyan),
                (nosePt, AppTheme.accentNeonGreen),
                (mouthPt, Color(hex: 0xFF4E50)),
                (chinPt, AppTheme.accentGold),
                (foreheadPt, AppTheme.accentPurple)
            ]

            for (pt, color) in points {
                let glowRect = CGRect(x: pt.x - 7, y: pt.y - 7, width: 14, height: 14)
                context.fill(Path(ellipseIn: glowRect), with: .color(color.opacity(0.35)))

                let dotRect = CGRect(x: pt.x - 3.5, y: pt.y - 3.5, width: 7, height: 7)
                let dotPath = Path(ellipseIn: dotRect)
                context.fill(dotPath, with: .color(.white))
                context.stroke(dotPath, with: .color(color), lineWidth: 1.5)
            }

            // 6. Telemetry Label Badge
            let tiltText = String(format: "Face Mesh · Tilt %.1f°", abs(landmarks.angleDeg))
            let resolvedText = context.resolve(
                Text(tiltText)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(AppTheme.accentCyan)
            )
            let badgeY = max(22, box.minY - 12)
            let badgeX = max(12, min(size.width - 170, box.minX + 4))
            let badgeRect = CGRect(x: badgeX, y: badgeY - 12, width: 158, height: 20)
            context.fill(Path(roundedRect: badgeRect, cornerRadius: 5), with: .color(Color(hex: 0x0A0C14, alpha: 0.85)))
            context.stroke(Path(roundedRect: badgeRect, cornerRadius: 5), with: .color(AppTheme.accentCyan), lineWidth: 1)
            context.draw(resolvedText, at: CGPoint(x: badgeRect.midX, y: badgeRect.midY), anchor: .center)
        }
    }
}
