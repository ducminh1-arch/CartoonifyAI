import Foundation

public struct TuningParams: Equatable, Sendable {
    public var warpFactor: Double
    public var chinTaper: Double
    public var eyeMagnify: Double
    public var lineStrength: Double
    public var saturation: Double
    public var brightness: Double
    public var enableFaceAlign: Bool
    public var showLandmarks: Bool
    public var overlayPosterBadge: Bool
    public var overlayActionBox: Bool

    public init(
        warpFactor: Double = 0.2,
        chinTaper: Double = 0.2,
        eyeMagnify: Double = 0.2,
        lineStrength: Double = 0.75,
        saturation: Double = 1.35,
        brightness: Double = 1.05,
        enableFaceAlign: Bool = true,
        showLandmarks: Bool = false,
        overlayPosterBadge: Bool = true,
        overlayActionBox: Bool = true
    ) {
        self.warpFactor = warpFactor
        self.chinTaper = chinTaper
        self.eyeMagnify = eyeMagnify
        self.lineStrength = lineStrength
        self.saturation = saturation
        self.brightness = brightness
        self.enableFaceAlign = enableFaceAlign
        self.showLandmarks = showLandmarks
        self.overlayPosterBadge = overlayPosterBadge
        self.overlayActionBox = overlayActionBox
    }

    public func applyingStyle(_ style: CartoonStyle) -> TuningParams {
        var copy = self
        copy.lineStrength = style.params.lineStrength
        copy.saturation = style.params.saturation
        copy.brightness = style.params.brightness
        copy.warpFactor = style.params.warpFactor
        copy.eyeMagnify = style.params.eyeMagnify
        if let chin = style.params.chinTaper {
            copy.chinTaper = chin
        }
        return copy
    }
}

