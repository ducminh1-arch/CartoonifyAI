import XCTest
import UIKit
import CartoonifyCore
@testable import Cartoonify

final class CartoonifyAppTests: XCTestCase {

    private func makeTestImage(width: Int = 64, height: Int = 48) -> UIImage {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1.0
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format)
        return renderer.image { ctx in
            UIColor(red: 0.85, green: 0.65, blue: 0.55, alpha: 1.0).setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    func testRgbaRoundTripPreservesDimensions() {
        let img = makeTestImage(width: 64, height: 48)
        guard let converted = ImageUtils.uiImageToRgba(img) else {
            XCTFail("Failed to convert UIImage to RGBA")
            return
        }
        XCTAssertEqual(64, converted.width)
        XCTAssertEqual(48, converted.height)
        XCTAssertEqual(64 * 48 * 4, converted.rgba.count)

        let roundTripped = ImageUtils.rgbaToUIImage(rgba: converted.rgba, width: 64, height: 48)
        XCTAssertNotNil(roundTripped)
        XCTAssertEqual(64, roundTripped?.cgImage?.width)
        XCTAssertEqual(48, roundTripped?.cgImage?.height)
    }

    func testScaleToMaxDimensionPreservesAspectRatio() {
        let img = makeTestImage(width: 200, height: 100)
        let scaled = ImageUtils.scaleToMaxDimension(img, maxDimension: 100)
        XCTAssertEqual(100, scaled.cgImage?.width)
        XCTAssertEqual(50, scaled.cgImage?.height)
    }

    func testClassicPipelineRunsThroughCartoonProcessor() throws {
        let img = makeTestImage(width: 64, height: 64)
        let processor = CartoonProcessor(onnxEngine: OnnxEngine())
        let options = CartoonifyOptions(styleId: "cartoon_avatar", maxDimension: 64)
        let result = try processor.processCartoonify(sourceImage: img, options: options)
        XCTAssertEqual(64, result.resultImage.cgImage?.width)
        XCTAssertEqual(64, result.resultImage.cgImage?.height)
        XCTAssertFalse(result.usedClassicFallback)
    }

    func testAllBackgroundTemplatesRenderExpectedDimensions() {
        let img = makeTestImage(width: 120, height: 150)
        for tpl in BackgroundTemplates.all {
            let out = BackgroundRenderer.compositeWithBackground(foreground: img, templateId: tpl.id)
            XCTAssertEqual(120, out.cgImage?.width, "Width mismatch for \(tpl.id)")
            XCTAssertEqual(150, out.cgImage?.height, "Height mismatch for \(tpl.id)")
        }
    }

    func testAllStyleOverlaysRenderExpectedDimensions() {
        let img = makeTestImage(width: 120, height: 150)
        for style in Styles.all {
            let out1 = OverlayRenderer.applyStyleOverlay(source: img, styleId: style.id, overlayPosterBadge: true, overlayActionBox: true)
            XCTAssertEqual(120, out1.cgImage?.width, "Overlay width mismatch for \(style.id)")
            XCTAssertEqual(150, out1.cgImage?.height, "Overlay height mismatch for \(style.id)")

            let out2 = OverlayRenderer.applyStyleOverlay(source: img, styleId: style.id, overlayPosterBadge: true, overlayActionBox: true)
            XCTAssertEqual(
                ImageUtils.uiImageToRgba(out1)?.rgba,
                ImageUtils.uiImageToRgba(out2)?.rgba,
                "Overlay should be deterministic for \(style.id)"
            )
        }
    }
}
