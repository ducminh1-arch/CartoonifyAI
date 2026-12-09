import Foundation

public enum Kuwahara {
    public static func applyKuwaharaFilter(
        src: [UInt8],
        dst: inout [UInt8],
        width: Int,
        height: Int,
        radius: Int = 3
    ) {
        let r = radius
        src.withUnsafeBufferPointer { s in
            dst.withUnsafeMutableBufferPointer { d in
                for y in 0..<height {
                    let yMin = max(0, y - r)
                    let yMax = min(height - 1, y + r)
                    for x in 0..<width {
                        let xMin = max(0, x - r)
                        let xMax = min(width - 1, x + r)

                        var minVar = Double.infinity
                        let centerIdx = (y * width + x) * 4
                        var bestR = Double(s[centerIdx])
                        var bestG = Double(s[centerIdx + 1])
                        var bestB = Double(s[centerIdx + 2])

                        for q in 0..<4 {
                            let x0: Int
                            let x1: Int
                            let y0: Int
                            let y1: Int
                            switch q {
                            case 0:
                                x0 = xMin; x1 = x; y0 = yMin; y1 = y
                            case 1:
                                x0 = x; x1 = xMax; y0 = yMin; y1 = y
                            case 2:
                                x0 = xMin; x1 = x; y0 = y; y1 = yMax
                            default:
                                x0 = x; x1 = xMax; y0 = y; y1 = yMax
                            }

                            var sumR = 0.0
                            var sumG = 0.0
                            var sumB = 0.0
                            var sumSqR = 0.0
                            var sumSqG = 0.0
                            var sumSqB = 0.0
                            var count = 0

                            for qy in y0...y1 {
                                let rowOffset = qy * width
                                for qx in x0...x1 {
                                    let idx = (rowOffset + qx) * 4
                                    let pr = Double(s[idx])
                                    let pg = Double(s[idx + 1])
                                    let pb = Double(s[idx + 2])
                                    sumR += pr
                                    sumG += pg
                                    sumB += pb
                                    sumSqR += pr * pr
                                    sumSqG += pg * pg
                                    sumSqB += pb * pb
                                    count += 1
                                }
                            }

                            if count > 0 {
                                let c = Double(count)
                                let mR = sumR / c
                                let mG = sumG / c
                                let mB = sumB / c
                                let totalVar = (sumSqR - c * mR * mR) +
                                    (sumSqG - c * mG * mG) +
                                    (sumSqB - c * mB * mB)
                                if totalVar < minVar {
                                    minVar = totalVar
                                    bestR = mR
                                    bestG = mG
                                    bestB = mB
                                }
                            }
                        }

                        d[centerIdx] = clampByte(jsRound(bestR))
                        d[centerIdx + 1] = clampByte(jsRound(bestG))
                        d[centerIdx + 2] = clampByte(jsRound(bestB))
                        d[centerIdx + 3] = s[centerIdx + 3]
                    }
                }
            }
        }
    }
}

