import Foundation

public enum InkEdges {
    public static func computeInkEdges(
        src: [UInt8],
        width: Int,
        height: Int,
        lineStrength: Double,
        styleId: String
    ) -> [UInt8] {
        var edgeMask = [UInt8](repeating: 0, count: width * height)
        guard width > 2, height > 2 else { return edgeMask }
        let threshold = max(15.0, 60.0 - lineStrength * 40.0)

        src.withUnsafeBufferPointer { s in
            edgeMask.withUnsafeMutableBufferPointer { mask in
                for y in 1..<(height - 1) {
                    for x in 1..<(width - 1) {
                        let idxT = ((y - 1) * width + x) * 4
                        let idxB = ((y + 1) * width + x) * 4
                        let idxL = (y * width + (x - 1)) * 4
                        let idxR = (y * width + (x + 1)) * 4

                        let lumT = (Double(s[idxT]) * 299.0 + Double(s[idxT + 1]) * 587.0 + Double(s[idxT + 2]) * 114.0) / 1000.0
                        let lumB = (Double(s[idxB]) * 299.0 + Double(s[idxB + 1]) * 587.0 + Double(s[idxB + 2]) * 114.0) / 1000.0
                        let lumL = (Double(s[idxL]) * 299.0 + Double(s[idxL + 1]) * 587.0 + Double(s[idxL + 2]) * 114.0) / 1000.0
                        let lumR = (Double(s[idxR]) * 299.0 + Double(s[idxR + 1]) * 587.0 + Double(s[idxR + 2]) * 114.0) / 1000.0

                        let gx = lumR - lumL
                        let gy = lumB - lumT
                        let mag = Foundation.sqrt(gx * gx + gy * gy)

                        if mag > threshold {
                            let val = min(255, jsRound((mag / 100.0) * 255.0 * lineStrength))
                            mask[y * width + x] = clampByte(val)
                        }
                    }
                }
            }
        }
        return edgeMask
    }
}

