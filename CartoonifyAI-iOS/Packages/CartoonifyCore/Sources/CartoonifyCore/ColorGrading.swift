import Foundation

public enum ColorGrading {
    public static func applyStyleColorGrading(
        dst: inout [UInt8],
        width: Int,
        height: Int,
        styleId: String,
        saturation: Double,
        brightness: Double,
        edgeMask: [UInt8]
    ) {
        let quantSteps: Int
        if styleId == "anime" || styleId == "game_poster" {
            quantSteps = 6
        } else if styleId == "comic_book" {
            quantSteps = 4
        } else {
            quantSteps = 12
        }
        let stepSize = 255.0 / Double(quantSteps)
        let pixelCount = width * height

        dst.withUnsafeMutableBufferPointer { d in
            edgeMask.withUnsafeBufferPointer { mask in
                for i in 0..<pixelCount {
                    let idx = i * 4
                    var r = Double(d[idx])
                    var g = Double(d[idx + 1])
                    var b = Double(d[idx + 2])

                    if quantSteps < 12 {
                        r = Foundation.floor(r / stepSize + 0.5) * stepSize
                        g = Foundation.floor(g / stepSize + 0.5) * stepSize
                        b = Foundation.floor(b / stepSize + 0.5) * stepSize
                    }

                    let gray = 0.299 * r + 0.587 * g + 0.114 * b
                    r = gray + (r - gray) * saturation
                    g = gray + (g - gray) * saturation
                    b = gray + (b - gray) * saturation

                    r *= brightness
                    g *= brightness
                    b *= brightness

                    switch styleId {
                    case "anime":
                        r = r * 1.05 + 8.0
                        b = b * 0.96 + 4.0
                    case "caricature":
                        r = r * 1.04 + 10.0
                        g = g * 0.98 + 4.0
                        b *= 0.88
                    case "pixar3d":
                        r = min(255.0, r * 1.08 + 12.0)
                        g = min(255.0, g * 1.05 + 8.0)
                    case "game_poster":
                        r = min(255.0, r * 1.15)
                        g = min(255.0, g * 1.05)
                        b = min(255.0, b * 0.95)
                    case "street_art":
                        if r > 150.0 { r = min(255.0, r * 1.2) }
                        if b > 120.0 { b = min(255.0, b * 1.25) }
                    case "cyberpunk":
                        r = min(255.0, r * 1.2 + 20.0)
                        b = min(255.0, b * 1.35 + 30.0)
                        g *= 0.8
                    default:
                        break
                    }

                    let edge = mask[i]
                    if edge > 0 {
                        let inkAlpha = Double(edge) / 255.0
                        let inkR: Double
                        let inkG: Double
                        let inkB: Double
                        switch styleId {
                        case "cyberpunk":
                            inkR = 0.0; inkG = 242.0; inkB = 254.0
                        case "street_art":
                            inkR = 15.0; inkG = 15.0; inkB = 25.0
                        default:
                            inkR = 25.0; inkG = 20.0; inkB = 30.0
                        }
                        r = r * (1.0 - inkAlpha) + inkR * inkAlpha
                        g = g * (1.0 - inkAlpha) + inkG * inkAlpha
                        b = b * (1.0 - inkAlpha) + inkB * inkAlpha
                    }

                    d[idx] = clampByte(jsRound(r))
                    d[idx + 1] = clampByte(jsRound(g))
                    d[idx + 2] = clampByte(jsRound(b))
                }
            }
        }
    }
}

