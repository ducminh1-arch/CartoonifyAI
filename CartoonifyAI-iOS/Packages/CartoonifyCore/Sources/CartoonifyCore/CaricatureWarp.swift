import Foundation

public enum CaricatureWarp {
    public static func applyCaricatureWarp(
        srcPixels: [UInt8],
        width: Int,
        height: Int,
        warpFactor: Double = 0.5,
        chinTaper: Double = 0.35,
        eyeMagnify: Double = 0.25,
        landmarks: FaceLandmarks? = nil
    ) -> [UInt8] {
        if warpFactor == 0.0 && chinTaper == 0.0 && eyeMagnify == 0.0 {
            return srcPixels
        }

        var outPixels = [UInt8](repeating: 0, count: width * height * 4)

        let headCx: Double
        let headCy: Double
        let headRadius: Double
        let chinCx: Double
        let chinCy: Double
        let chinRadius: Double
        let leftEyeX: Double
        let leftEyeY: Double
        let rightEyeX: Double
        let rightEyeY: Double
        let eyeRadius: Double

        if let lm = landmarks, lm.detected {
            let bbox = lm.boundingBox
            headCx = (lm.leftEye.x + lm.rightEye.x) / 2.0
            headCy = bbox.y + bbox.height * 0.38
            headRadius = max(bbox.width, bbox.height) * 0.68

            chinCx = lm.chin.x
            chinCy = lm.chin.y
            chinRadius = bbox.width * 0.55

            leftEyeX = lm.leftEye.x
            leftEyeY = lm.leftEye.y
            rightEyeX = lm.rightEye.x
            rightEyeY = lm.rightEye.y
            eyeRadius = Foundation.hypot(rightEyeX - leftEyeX, rightEyeY - leftEyeY) * 0.45
        } else {
            let minDim = Double(min(width, height))
            headCx = Double(width) * 0.5
            headCy = Double(height) * 0.42
            headRadius = minDim * 0.48

            chinCx = Double(width) * 0.5
            chinCy = Double(height) * 0.72
            chinRadius = minDim * 0.42

            leftEyeX = Double(width) * 0.40
            leftEyeY = Double(height) * 0.39
            rightEyeX = Double(width) * 0.60
            rightEyeY = Double(height) * 0.39
            eyeRadius = minDim * 0.16
        }

        srcPixels.withUnsafeBufferPointer { s in
            outPixels.withUnsafeMutableBufferPointer { out in
                for y in 0..<height {
                    for x in 0..<width {
                        var srcX = Double(x)
                        var srcY = Double(y)

                        if warpFactor > 0.0 {
                            let dx = srcX - headCx
                            let dy = srcY - headCy
                            let dist = Foundation.sqrt(dx * dx + dy * dy)
                            if dist < headRadius {
                                let normDist = dist / headRadius
                                let t = 1.0 - normDist * normDist
                                let strength = warpFactor * 0.48 * t * t
                                let factor = 1.0 - strength
                                srcX = headCx + dx * factor
                                srcY = headCy + dy * factor
                            }
                        }

                        if chinTaper > 0.0 {
                            let cdx = srcX - chinCx
                            let cdy = srcY - chinCy
                            let cDist = Foundation.sqrt(cdx * cdx + cdy * cdy)
                            if cDist < chinRadius && srcY > headCy {
                                let normCDist = cDist / chinRadius
                                let t = 1.0 - normCDist
                                let taperStrength = chinTaper * 0.42 * t * t
                                let factor = 1.0 + taperStrength
                                srcX = chinCx + cdx * factor
                                srcY = chinCy + cdy * factor
                            }
                        }

                        if eyeMagnify > 0.0 {
                            let ldx = srcX - leftEyeX
                            let ldy = srcY - leftEyeY
                            let lDist = Foundation.sqrt(ldx * ldx + ldy * ldy)
                            if lDist < eyeRadius {
                                let normL = lDist / eyeRadius
                                let t = 1.0 - normL * normL
                                let eyeStrength = eyeMagnify * 0.38 * t * t
                                srcX = leftEyeX + ldx * (1.0 - eyeStrength)
                                srcY = leftEyeY + ldy * (1.0 - eyeStrength)
                            } else {
                                let rdx = srcX - rightEyeX
                                let rdy = srcY - rightEyeY
                                let rDist = Foundation.sqrt(rdx * rdx + rdy * rdy)
                                if rDist < eyeRadius {
                                    let normR = rDist / eyeRadius
                                    let t = 1.0 - normR * normR
                                    let eyeStrength = eyeMagnify * 0.38 * t * t
                                    srcX = rightEyeX + rdx * (1.0 - eyeStrength)
                                    srcY = rightEyeY + rdy * (1.0 - eyeStrength)
                                }
                            }
                        }

                        sampleBilinear(
                            pixels: s,
                            width: width,
                            height: height,
                            xIn: srcX,
                            yIn: srcY,
                            outPixels: out,
                            outIdx: (y * width + x) * 4
                        )
                    }
                }
            }
        }

        return outPixels
    }

    @inline(__always)
    private static func sampleBilinear(
        pixels: UnsafeBufferPointer<UInt8>,
        width: Int,
        height: Int,
        xIn: Double,
        yIn: Double,
        outPixels: UnsafeMutableBufferPointer<UInt8>,
        outIdx: Int
    ) {
        var x = xIn
        var y = yIn
        let maxW = Double(width) - 1.0
        let maxH = Double(height) - 1.0
        if x < 0.0 { x = 0.0 }
        if x >= maxW { x = Double(width) - 1.001 }
        if y < 0.0 { y = 0.0 }
        if y >= maxH { y = Double(height) - 1.001 }

        let x0 = Int(Foundation.floor(x))
        let x1 = min(width - 1, x0 + 1)
        let y0 = Int(Foundation.floor(y))
        let y1 = min(height - 1, y0 + 1)

        let wx = x - Double(x0)
        let wy = y - Double(y0)

        let idx00 = (y0 * width + x0) * 4
        let idx10 = (y0 * width + x1) * 4
        let idx01 = (y1 * width + x0) * 4
        let idx11 = (y1 * width + x1) * 4

        for c in 0..<4 {
            let top = Double(pixels[idx00 + c]) * (1.0 - wx) + Double(pixels[idx10 + c]) * wx
            let bottom = Double(pixels[idx01 + c]) * (1.0 - wx) + Double(pixels[idx11 + c]) * wx
            outPixels[outIdx + c] = clampByte(jsRound(top * (1.0 - wy) + bottom * wy))
        }
    }
}

