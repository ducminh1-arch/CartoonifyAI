import Foundation
import UIKit
import CartoonifyCore

public struct CartoonifyOptions {
    public var styleId: String
    public var warpFactor: Double
    public var chinTaper: Double
    public var eyeMagnify: Double
    public var enableFaceAlign: Bool
    public var backgroundTemplate: String
    public var lineStrength: Double
    public var saturation: Double
    public var brightness: Double
    public var overlayPosterBadge: Bool
    public var overlayActionBox: Bool
    public var maxDimension: Int
    public var useCoreML: Bool

    public init(
        styleId: String = "anime",
        warpFactor: Double = 0.2,
        chinTaper: Double = 0.2,
        eyeMagnify: Double = 0.2,
        enableFaceAlign: Bool = true,
        backgroundTemplate: String = "none",
        lineStrength: Double = 0.75,
        saturation: Double = 1.35,
        brightness: Double = 1.05,
        overlayPosterBadge: Bool = true,
        overlayActionBox: Bool = true,
        maxDimension: Int = 1080,
        useCoreML: Bool = false
    ) {
        self.styleId = styleId
        self.warpFactor = warpFactor
        self.chinTaper = chinTaper
        self.eyeMagnify = eyeMagnify
        self.enableFaceAlign = enableFaceAlign
        self.backgroundTemplate = backgroundTemplate
        self.lineStrength = lineStrength
        self.saturation = saturation
        self.brightness = brightness
        self.overlayPosterBadge = overlayPosterBadge
        self.overlayActionBox = overlayActionBox
        self.maxDimension = maxDimension
        self.useCoreML = useCoreML
    }
}

public struct CartoonifyDiagnostics {
    public let detected: Bool
    public let angleDeg: Double
    public let confidence: Double
    public let detectorName: String
}

public struct CartoonifyResult {
    public let resultImage: UIImage
    public let workingSourceImage: UIImage
    public let landmarks: FaceLandmarks?
    public let diagnostics: CartoonifyDiagnostics
    public let processingTimeMs: Int
    public let modelUsed: String
    public let delegateUsed: String
    public let usedClassicFallback: Bool
}

public final class CartoonProcessor {
    private let onnxEngine: OnnxEngine

    public init(onnxEngine: OnnxEngine) {
        self.onnxEngine = onnxEngine
    }

    public func processCartoonify(
        sourceImage: UIImage,
        options: CartoonifyOptions,
        onProgress: ((String, Int) -> Void)? = nil
    ) throws -> CartoonifyResult {
        try autoreleasepool {
            let start = Date()
            guard let style = Styles.find(id: options.styleId) else {
                throw NSError(domain: "CartoonProcessor", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unknown style \(options.styleId)"])
            }

            // Step 1: Scale so longer side <= maxDimension
            onProgress?("Scaling image...", 10)
            var baseImage = ImageUtils.scaleToMaxDimension(sourceImage, maxDimension: options.maxDimension)
            guard var converted = ImageUtils.uiImageToRgba(baseImage) else {
                throw NSError(domain: "CartoonProcessor", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to decode RGBA"])
            }

            // Step 2: Face detection + optional tilt alignment
            onProgress?("Detecting face landmarks...", 20)
            var (landmarks, detectorName) = VisionFaceDetector.detectFaceLandmarks(image: baseImage, rgba: converted.rgba)

            if options.enableFaceAlign && landmarks.detected && abs(landmarks.angleDeg) > 1.2 {
                onProgress?("Aligning face (\(landmarks.angleDeg)°)...", 30)
                let alignedPair: (UIImage, (rgba: [UInt8], width: Int, height: Int)?) = autoreleasepool {
                    let alignedImg = VisionFaceDetector.alignAndCropFace(
                        sourceImage: baseImage,
                        landmarks: landmarks,
                        targetSize: max(converted.width, converted.height)
                    )
                    return (alignedImg, ImageUtils.uiImageToRgba(alignedImg))
                }
                if let alignedConverted = alignedPair.1 {
                    baseImage = alignedPair.0
                    converted = alignedConverted
                    let reDetected = VisionFaceDetector.detectFaceLandmarks(image: baseImage, rgba: converted.rgba)
                    landmarks = reDetected.landmarks
                    detectorName = reDetected.detectorName
                }
            }

            try Task.checkCancellation()

            // Step 3: Caricature warp
            let warpedRgba: [UInt8] = autoreleasepool {
                if options.warpFactor > 0.05 ||
                    options.chinTaper > 0.05 ||
                    options.eyeMagnify > 0.05 ||
                    options.styleId == "caricature" {
                    onProgress?("Applying caricature warp...", 40)
                    return CaricatureWarp.applyCaricatureWarp(
                        srcPixels: converted.rgba,
                        width: converted.width,
                        height: converted.height,
                        warpFactor: options.warpFactor,
                        chinTaper: options.chinTaper,
                        eyeMagnify: options.eyeMagnify,
                        landmarks: landmarks
                    )
                } else {
                    return converted.rgba
                }
            }

            try Task.checkCancellation()

            // Step 4: AI inference or classic filter
            var modelUsed = "Classic Filter (Kuwahara + Sobel)"
            var delegateUsed = "CPU (Swift)"
            var usedClassicFallback = false
            let styledRgba: [UInt8] = try autoreleasepool {
                if style.usesAi {
                    do {
                        let inf = try onnxEngine.runInference(
                            rgba: warpedRgba,
                            width: converted.width,
                            height: converted.height,
                            model: style.aiModel,
                            useCoreML: options.useCoreML,
                            onProgress: onProgress
                        )
                        modelUsed = "\(inf.modelFileName) (\(inf.inputWidth)×\(inf.inputHeight))"
                        delegateUsed = inf.delegate
                        onProgress?("Enhancing colors...", 88)
                        return ColorBoost.applyCartoonColorBoost(
                            rgba: inf.rgba,
                            width: converted.width,
                            height: converted.height,
                            styleId: style.id
                        )
                    } catch {
                        usedClassicFallback = true
                        modelUsed = "Classic Filter Fallback"
                        delegateUsed = "CPU (Swift)"
                        onProgress?("Applying classic filter fallback...", 75)
                        return StyleFilter.applyClassicFilters(
                            src: warpedRgba,
                            width: converted.width,
                            height: converted.height,
                            styleId: style.id,
                            lineStrength: options.lineStrength,
                            saturation: options.saturation,
                            brightness: options.brightness
                        )
                    }
                } else {
                    onProgress?("Applying classic cartoon filter...", 65)
                    return StyleFilter.applyClassicFilters(
                        src: warpedRgba,
                        width: converted.width,
                        height: converted.height,
                        styleId: style.id,
                        lineStrength: options.lineStrength,
                        saturation: options.saturation,
                        brightness: options.brightness
                    )
                }
            }

            try Task.checkCancellation()

            // Step 5: Background Template Composition
            onProgress?("Compositing background...", 92)
            let compositedImage: UIImage = try autoreleasepool {
                guard let styledImage = ImageUtils.rgbaToUIImage(rgba: styledRgba, width: converted.width, height: converted.height) else {
                    throw NSError(domain: "CartoonProcessor", code: -3, userInfo: [NSLocalizedDescriptionKey: "Failed to encode result UIImage"])
                }
                if !options.backgroundTemplate.isEmpty && options.backgroundTemplate != "none" {
                    return BackgroundRenderer.compositeWithBackground(foreground: styledImage, templateId: options.backgroundTemplate)
                } else {
                    return styledImage
                }
            }

            // Step 6: Style-specific graphical overlays
            onProgress?("Adding style overlay...", 96)
            let resultImage: UIImage = autoreleasepool {
                OverlayRenderer.applyStyleOverlay(
                    source: compositedImage,
                    styleId: style.id,
                    overlayPosterBadge: options.overlayPosterBadge,
                    overlayActionBox: options.overlayActionBox
                )
            }

            // Step 7: Return diagnostics
            onProgress?("Finalizing...", 100)

            let elapsedMs = Int(Date().timeIntervalSince(start) * 1000.0)
            return CartoonifyResult(
                resultImage: resultImage,
                workingSourceImage: baseImage,
                landmarks: landmarks,
                diagnostics: CartoonifyDiagnostics(
                    detected: landmarks.detected,
                    angleDeg: landmarks.angleDeg,
                    confidence: landmarks.confidence,
                    detectorName: detectorName
                ),
                processingTimeMs: elapsedMs,
                modelUsed: modelUsed,
                delegateUsed: delegateUsed,
                usedClassicFallback: usedClassicFallback
            )
        }
    }
}

