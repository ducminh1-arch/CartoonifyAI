import Foundation

public struct Point2D: Equatable, Sendable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

public struct BoundingBox: Equatable, Sendable {
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

public struct FaceLandmarks: Equatable, Sendable {
    public let detected: Bool
    public let boundingBox: BoundingBox
    public let leftEye: Point2D
    public let rightEye: Point2D
    public let noseTip: Point2D
    public let mouthCenter: Point2D
    public let chin: Point2D
    public let forehead: Point2D
    public let angleDeg: Double
    public let confidence: Double

    public init(
        detected: Bool,
        boundingBox: BoundingBox,
        leftEye: Point2D,
        rightEye: Point2D,
        noseTip: Point2D,
        mouthCenter: Point2D,
        chin: Point2D,
        forehead: Point2D,
        angleDeg: Double,
        confidence: Double
    ) {
        self.detected = detected
        self.boundingBox = boundingBox
        self.leftEye = leftEye
        self.rightEye = rightEye
        self.noseTip = noseTip
        self.mouthCenter = mouthCenter
        self.chin = chin
        self.forehead = forehead
        self.angleDeg = angleDeg
        self.confidence = confidence
    }
}

public struct AlignmentTransform: Equatable, Sendable {
    public let scale: Double
    public let angleDeg: Double
    public let eyesMidX: Double
    public let eyesMidY: Double
    public let targetSize: Int
    public let targetCenterX: Double
    public let targetCenterY: Double
}

public enum Landmarks {
    public static func computeEyeAngleDeg(leftEye: Point2D, rightEye: Point2D) -> Double {
        let dx = rightEye.x - leftEye.x
        let dy = rightEye.y - leftEye.y
        let angleDeg = (Foundation.atan2(dy, dx) * 180.0) / Double.pi
        return Double(jsRound(angleDeg * 10.0)) / 10.0
    }

    public static func fillMissingLandmarks(
        bbox: BoundingBox,
        leftEye: Point2D? = nil,
        rightEye: Point2D? = nil,
        noseTip: Point2D? = nil,
        mouthCenter: Point2D? = nil,
        confidence: Double = 0.96
    ) -> FaceLandmarks {
        let le = leftEye ?? Point2D(x: bbox.x + bbox.width * 0.35, y: bbox.y + bbox.height * 0.37)
        let re = rightEye ?? Point2D(x: bbox.x + bbox.width * 0.65, y: bbox.y + bbox.height * 0.37)
        let nose = noseTip ?? Point2D(x: bbox.x + bbox.width * 0.50, y: bbox.y + bbox.height * 0.55)
        let mouth = mouthCenter ?? Point2D(x: bbox.x + bbox.width * 0.50, y: bbox.y + bbox.height * 0.75)
        let chin = Point2D(x: bbox.x + bbox.width * 0.50, y: bbox.y + bbox.height * 0.95)
        let forehead = Point2D(x: bbox.x + bbox.width * 0.50, y: bbox.y + bbox.height * 0.08)
        let angleDeg = computeEyeAngleDeg(leftEye: le, rightEye: re)

        return FaceLandmarks(
            detected: true,
            boundingBox: bbox,
            leftEye: le,
            rightEye: re,
            noseTip: nose,
            mouthCenter: mouth,
            chin: chin,
            forehead: forehead,
            angleDeg: angleDeg,
            confidence: confidence
        )
    }

    public static func estimateFacialGeometry(rgba: [UInt8], width: Int, height: Int) -> FaceLandmarks {
        let sampleW = 160
        let sampleH = 160

        var sumX = 0.0
        var sumY = 0.0
        var skinCount = 0
        var minX = sampleW
        var maxX = 0
        var minY = sampleH
        var maxY = 0

        let scaleSrcX = Double(width) / Double(sampleW)
        let scaleSrcY = Double(height) / Double(sampleH)

        rgba.withUnsafeBufferPointer { buf in
            for y in 0..<sampleH {
                let srcY = min(height - 1, Int(Foundation.floor(Double(y) * scaleSrcY)))
                for x in 0..<sampleW {
                    let srcX = min(width - 1, Int(Foundation.floor(Double(x) * scaleSrcX)))
                    let idx = (srcY * width + srcX) * 4
                    let r = Double(buf[idx])
                    let g = Double(buf[idx + 1])
                    let b = Double(buf[idx + 2])

                    let yVal = 0.299 * r + 0.587 * g + 0.114 * b
                    let cb = 128.0 - 0.168736 * r - 0.331264 * g + 0.5 * b
                    let cr = 128.0 + 0.5 * r - 0.418688 * g - 0.081312 * b

                    let isSkin = cb >= 77.0 && cb <= 135.0 && cr >= 130.0 && cr <= 175.0 && yVal > 40.0
                    if isSkin {
                        sumX += Double(x)
                        sumY += Double(y)
                        skinCount += 1
                        if x < minX { minX = x }
                        if x > maxX { maxX = x }
                        if y < minY { minY = y }
                        if y > maxY { maxY = y }
                    }
                }
            }
        }

        let w = Double(width)
        let h = Double(height)
        let bbox: BoundingBox
        let leftEye: Point2D
        let rightEye: Point2D
        let noseTip: Point2D
        let mouthCenter: Point2D
        let chin: Point2D
        let forehead: Point2D
        var angleDeg = 0.0
        let confidence: Double

        if Double(skinCount) > Double(sampleW * sampleH) * 0.04 {
            let scaleX = w / Double(sampleW)
            let scaleY = h / Double(sampleH)

            let centerX = (sumX / Double(skinCount)) * scaleX
            let centerY = (sumY / Double(skinCount)) * scaleY

            let boxW = max(w * 0.35, min(w * 0.85, Double(maxX - minX + 20) * scaleX))
            let boxH = max(h * 0.45, min(h * 0.85, Double(maxY - minY + 20) * scaleY))

            let boxX = max(0.0, min(w - boxW, centerX - boxW / 2.0))
            let boxY = max(0.0, min(h - boxH, centerY - boxH * 0.52))

            bbox = BoundingBox(x: boxX, y: boxY, width: boxW, height: boxH)
            leftEye = Point2D(x: boxX + boxW * 0.34, y: boxY + boxH * 0.36)
            rightEye = Point2D(x: boxX + boxW * 0.66, y: boxY + boxH * 0.36)
            noseTip = Point2D(x: boxX + boxW * 0.50, y: boxY + boxH * 0.54)
            mouthCenter = Point2D(x: boxX + boxW * 0.50, y: boxY + boxH * 0.74)
            chin = Point2D(x: boxX + boxW * 0.50, y: boxY + boxH * 0.94)
            forehead = Point2D(x: boxX + boxW * 0.50, y: boxY + boxH * 0.08)

            angleDeg = computeEyeAngleDeg(leftEye: leftEye, rightEye: rightEye)
            confidence = 0.92
        } else {
            bbox = BoundingBox(x: w * 0.15, y: h * 0.10, width: w * 0.70, height: h * 0.80)
            leftEye = Point2D(x: w * 0.38, y: h * 0.38)
            rightEye = Point2D(x: w * 0.62, y: h * 0.38)
            noseTip = Point2D(x: w * 0.50, y: h * 0.53)
            mouthCenter = Point2D(x: w * 0.50, y: h * 0.71)
            chin = Point2D(x: w * 0.50, y: h * 0.88)
            forehead = Point2D(x: w * 0.50, y: h * 0.14)
            confidence = 0.75
        }

        return FaceLandmarks(
            detected: true,
            boundingBox: bbox,
            leftEye: leftEye,
            rightEye: rightEye,
            noseTip: noseTip,
            mouthCenter: mouthCenter,
            chin: chin,
            forehead: forehead,
            angleDeg: angleDeg,
            confidence: confidence
        )
    }

    public static func computeAlignmentTransform(landmarks: FaceLandmarks, targetSize: Int = 512) -> AlignmentTransform {
        let eyesMidX = (landmarks.leftEye.x + landmarks.rightEye.x) / 2.0
        let eyesMidY = (landmarks.leftEye.y + landmarks.rightEye.y) / 2.0
        let eyeDistance = Foundation.hypot(
            landmarks.rightEye.x - landmarks.leftEye.x,
            landmarks.rightEye.y - landmarks.leftEye.y
        )
        let targetEyeDist = Double(targetSize) * 0.31
        let scale = targetEyeDist / max(20.0, eyeDistance)

        return AlignmentTransform(
            scale: scale,
            angleDeg: landmarks.angleDeg,
            eyesMidX: eyesMidX,
            eyesMidY: eyesMidY,
            targetSize: targetSize,
            targetCenterX: Double(targetSize) * 0.5,
            targetCenterY: Double(targetSize) * 0.40
        )
    }
}

