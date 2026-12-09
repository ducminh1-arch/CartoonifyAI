import Foundation

public enum TensorLayout: Sendable {
    case nhwc
    case nchw
}

public struct PreprocessedTensor: Equatable, Sendable {
    public let data: [Float]
    public let dims: [Int]
}

public enum TensorIO {
    public static func preprocessImage(
        rgba: [UInt8],
        width: Int,
        height: Int,
        targetSize: Int,
        layout: TensorLayout = .nhwc
    ) -> PreprocessedTensor {
        preprocessImage(
            rgba: rgba,
            width: width,
            height: height,
            targetWidth: targetSize,
            targetHeight: targetSize,
            layout: layout
        )
    }

    public static func preprocessImage(
        rgba: [UInt8],
        width: Int,
        height: Int,
        targetWidth: Int,
        targetHeight: Int,
        layout: TensorLayout = .nhwc
    ) -> PreprocessedTensor {
        let isNCHW = (layout == .nchw)
        var tensor = [Float](repeating: 0, count: 1 * 3 * targetHeight * targetWidth)

        let scaleX = Double(width) / Double(targetWidth)
        let scaleY = Double(height) / Double(targetHeight)
        let channelSize = targetHeight * targetWidth

        rgba.withUnsafeBufferPointer { pixels in
            tensor.withUnsafeMutableBufferPointer { out in
                for y in 0..<targetHeight {
                    for x in 0..<targetWidth {
                        let srcX = Double(x) * scaleX
                        let srcY = Double(y) * scaleY
                        let x0 = Int(Foundation.floor(srcX))
                        let y0 = Int(Foundation.floor(srcY))
                        let x1 = min(x0 + 1, width - 1)
                        let y1 = min(y0 + 1, height - 1)
                        let wx = srcX - Double(x0)
                        let wy = srcY - Double(y0)

                        let i00 = (y0 * width + x0) * 4
                        let i10 = (y0 * width + x1) * 4
                        let i01 = (y1 * width + x0) * 4
                        let i11 = (y1 * width + x1) * 4

                        for c in 0..<3 {
                            let v = (Double(pixels[i00 + c]) * (1.0 - wx) + Double(pixels[i10 + c]) * wx) * (1.0 - wy) +
                                (Double(pixels[i01 + c]) * (1.0 - wx) + Double(pixels[i11 + c]) * wx) * wy
                            let norm = Float((v / 127.5) - 1.0)

                            if isNCHW {
                                out[c * channelSize + y * targetWidth + x] = norm
                            } else {
                                out[(y * targetWidth + x) * 3 + c] = norm
                            }
                        }
                    }
                }
            }
        }

        let dims = isNCHW ? [1, 3, targetHeight, targetWidth] : [1, targetHeight, targetWidth, 3]
        return PreprocessedTensor(data: tensor, dims: dims)
    }

    public static func postprocessOutput(
        outputData: [Float],
        dims: [Int],
        origWidth: Int,
        origHeight: Int
    ) -> [UInt8] {
        let isNCHW = dims.count == 4 && dims[1] == 3
        let h = isNCHW ? dims[2] : dims[1]
        let w = isNCHW ? dims[3] : dims[2]
        let channelSize = h * w

        var rgbaOut = [UInt8](repeating: 0, count: origWidth * origHeight * 4)
        let scaleX = Double(w) / Double(origWidth)
        let scaleY = Double(h) / Double(origHeight)

        outputData.withUnsafeBufferPointer { data in
            rgbaOut.withUnsafeMutableBufferPointer { out in
                for y in 0..<origHeight {
                    for x in 0..<origWidth {
                        let srcX = Double(x) * scaleX
                        let srcY = Double(y) * scaleY
                        let x0 = Int(Foundation.floor(srcX))
                        let y0 = Int(Foundation.floor(srcY))
                        let x1 = min(x0 + 1, w - 1)
                        let y1 = min(y0 + 1, h - 1)
                        let wx = srcX - Double(x0)
                        let wy = srcY - Double(y0)

                        let outIdx = (y * origWidth + x) * 4

                        for c in 0..<3 {
                            let v00: Double
                            let v10: Double
                            let v01: Double
                            let v11: Double
                            if isNCHW {
                                let offset = c * channelSize
                                v00 = Double(data[offset + y0 * w + x0])
                                v10 = Double(data[offset + y0 * w + x1])
                                v01 = Double(data[offset + y1 * w + x0])
                                v11 = Double(data[offset + y1 * w + x1])
                            } else {
                                v00 = Double(data[(y0 * w + x0) * 3 + c])
                                v10 = Double(data[(y0 * w + x1) * 3 + c])
                                v01 = Double(data[(y1 * w + x0) * 3 + c])
                                v11 = Double(data[(y1 * w + x1) * 3 + c])
                            }

                            let v = (v00 * (1.0 - wx) + v10 * wx) * (1.0 - wy) +
                                (v01 * (1.0 - wx) + v11 * wx) * wy

                            let byteVal: Int
                            if v < 3.0 && v > -3.0 {
                                byteVal = jsRound((v + 1.0) * 127.5)
                            } else {
                                byteVal = jsRound(v)
                            }
                            out[outIdx + c] = clampByte(byteVal)
                        }
                        out[outIdx + 3] = 255
                    }
                }
            }
        }
        return rgbaOut
    }

    public static func computeAspectPreservingSize(
        width: Int,
        height: Int,
        longSide: Int = 512,
        multipleOf: Int = 8
    ) -> (width: Int, height: Int) {
        let maxSide = max(1, max(width, height))
        let scale = Double(longSide) / Double(maxSide)
        let rawW = max(1, jsRound(Double(width) * scale))
        let rawH = max(1, jsRound(Double(height) * scale))
        let roundW = Int(Foundation.ceil(Double(rawW) / Double(multipleOf))) * multipleOf
        let roundH = Int(Foundation.ceil(Double(rawH) / Double(multipleOf))) * multipleOf
        return (roundW, roundH)
    }
}

