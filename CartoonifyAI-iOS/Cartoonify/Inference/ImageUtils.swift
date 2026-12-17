import UIKit
import CoreGraphics

public extension UIImage {
    /// Returns a copy of this image with orientation normalized to `.up`.
    func normalizedOrientation() -> UIImage {
        ImageUtils.normalizeOrientation(self)
    }
}

public enum ImageUtils {

    public static func normalizeOrientation(_ image: UIImage) -> UIImage {
        if image.imageOrientation == .up, image.scale == 1.0 {
            return image
        }
        return autoreleasepool {
            let pixelSize = CGSize(
                width: max(1, (image.size.width * image.scale).rounded()),
                height: max(1, (image.size.height * image.scale).rounded())
            )
            let format = UIGraphicsImageRendererFormat.default()
            format.scale = 1.0
            format.opaque = false
            let renderer = UIGraphicsImageRenderer(size: pixelSize, format: format)
            return renderer.image { _ in
                image.draw(in: CGRect(origin: .zero, size: pixelSize))
            }
        }
    }

    public static func scaleToMaxDimension(_ image: UIImage, maxDimension: Int) -> UIImage {
        let upright = normalizeOrientation(image)
        guard let cg = upright.cgImage else { return upright }
        let w = cg.width
        let h = cg.height
        let maxSide = max(w, h)
        if maxSide <= maxDimension {
            return upright
        }
        let scale = Double(maxDimension) / Double(maxSide)
        let targetW = max(1, Int((Double(w) * scale).rounded()))
        let targetH = max(1, Int((Double(h) * scale).rounded()))

        return autoreleasepool {
            let format = UIGraphicsImageRendererFormat.default()
            format.scale = 1.0
            format.opaque = false
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: targetW, height: targetH), format: format)
            return renderer.image { _ in
                upright.draw(in: CGRect(x: 0, y: 0, width: targetW, height: targetH))
            }
        }
    }

    public static func uiImageToRgba(_ image: UIImage) -> (rgba: [UInt8], width: Int, height: Int)? {
        autoreleasepool {
            let upright = normalizeOrientation(image)
            guard let cg = upright.cgImage else { return nil }
            let width = cg.width
            let height = cg.height
            var rgba = [UInt8](repeating: 0, count: width * height * 4)

            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue

            let success = rgba.withUnsafeMutableBytes { ptr -> Bool in
                guard let baseAddress = ptr.baseAddress,
                      let ctx = CGContext(
                        data: baseAddress,
                        width: width,
                        height: height,
                        bitsPerComponent: 8,
                        bytesPerRow: width * 4,
                        space: colorSpace,
                        bitmapInfo: bitmapInfo
                      ) else {
                    return false
                }
                ctx.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
                return true
            }

            return success ? (rgba, width, height) : nil
        }
    }

    public static func rgbaToUIImage(rgba: [UInt8], width: Int, height: Int) -> UIImage? {
        guard width > 0, height > 0, rgba.count >= width * height * 4 else { return nil }
        return autoreleasepool {
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
            let data = Data(rgba)
            guard let provider = CGDataProvider(data: data as CFData),
                  let cgImage = CGImage(
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bitsPerPixel: 32,
                    bytesPerRow: width * 4,
                    space: colorSpace,
                    bitmapInfo: CGBitmapInfo(rawValue: bitmapInfo),
                    provider: provider,
                    decode: nil,
                    shouldInterpolate: true,
                    intent: .defaultIntent
                  ) else {
                return nil
            }
            return UIImage(cgImage: cgImage, scale: 1.0, orientation: .up)
        }
    }

    public static func loadSampleImage(fileName: String) -> UIImage? {
        let nsName = fileName as NSString
        let name = nsName.deletingPathExtension
        let ext = nsName.pathExtension.isEmpty ? "jpg" : nsName.pathExtension
        if let url = Bundle.main.url(forResource: name, withExtension: ext, subdirectory: "Samples"),
           let img = UIImage(contentsOfFile: url.path) {
            return img
        }
        if let url = Bundle.main.url(forResource: name, withExtension: ext),
           let img = UIImage(contentsOfFile: url.path) {
            return img
        }
        return nil
    }
}
