import XCTest
@testable import CartoonifyCore

final class CoreGoldenTests: XCTestCase {

    private func makeSyntheticImage(width: Int = 48, height: Int = 48) -> [UInt8] {
        var rgba = [UInt8](repeating: 0, count: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                let idx = (y * width + x) * 4
                rgba[idx] = UInt8((x * 5 + y * 3) % 256)
                rgba[idx + 1] = UInt8((x * y) % 256)
                rgba[idx + 2] = UInt8((255 - 4 * x + y) & 0xFF)
                rgba[idx + 3] = 255
            }
        }
        return rgba
    }

    private func rgbSum(_ rgba: [UInt8]) -> Int {
        var sum = 0
        var i = 0
        while i < rgba.count {
            sum += Int(rgba[i]) + Int(rgba[i + 1]) + Int(rgba[i + 2])
            i += 4
        }
        return sum
    }

    private func pixelRgb(_ rgba: [UInt8], width: Int, x: Int, y: Int) -> (Int, Int, Int) {
        let idx = (y * width + x) * 4
        return (Int(rgba[idx]), Int(rgba[idx + 1]), Int(rgba[idx + 2]))
    }

    private func assertRgbNear(_ expected: (Int, Int, Int), _ actual: (Int, Int, Int), _ label: String) {
        XCTAssertLessThanOrEqual(abs(expected.0 - actual.0), 1, "\(label) R")
        XCTAssertLessThanOrEqual(abs(expected.1 - actual.1), 1, "\(label) G")
        XCTAssertLessThanOrEqual(abs(expected.2 - actual.2), 1, "\(label) B")
    }

    private func assertSumNear(_ expected: Int, _ actual: Int, _ label: String) {
        let tol = Double(expected) * 0.001
        XCTAssertLessThanOrEqual(abs(Double(expected - actual)), tol, "\(label) sum expected \(expected), got \(actual)")
    }

    func testSyntheticImageMatchesGolden() {
        let s = makeSyntheticImage()
        XCTAssertEqual(907_712, rgbSum(s))
        let p = pixelRgb(s, width: 48, x: 10, y: 10)
        XCTAssertEqual(80, p.0)
        XCTAssertEqual(100, p.1)
        XCTAssertEqual(225, p.2)
    }

    func testKuwaharaRadius3MatchesGolden() {
        let s = makeSyntheticImage()
        var dst = [UInt8](repeating: 0, count: s.count)
        Kuwahara.applyKuwaharaFilter(src: s, dst: &dst, width: 48, height: 48, radius: 3)
        assertSumNear(878_688, rgbSum(dst), "kuwahara_r3")
        assertRgbNear((68, 72, 230), pixelRgb(dst, width: 48, x: 10, y: 10), "kuwahara_r3 (10,10)")
    }

    func testClassicPipelineAll11StylesMatchGolden() {
        let s = makeSyntheticImage()
        let cases: [(id: String, edgePixels: Int, sum: Int, p10: (Int, Int, Int), p30: (Int, Int, Int))] = [
            ("cartoon_avatar", 393, 867_539, (57, 51, 255), (240, 95, 183)),
            ("anime", 301, 926_312, (49, 39, 255), (255, 74, 194)),
            ("caricature", 455, 825_974, (70, 56, 237), (242, 100, 153)),
            ("pixar3d", 197, 1_013_426, (79, 68, 255), (255, 119, 193)),
            ("game_poster", 393, 866_010, (39, 35, 255), (255, 67, 177)),
            ("street_art", 511, 905_505, (54, 48, 255), (255, 89, 234)),
            ("action_figure", 246, 896_845, (58, 53, 255), (239, 98, 184)),
            ("comic_book", 511, 821_671, (55, 55, 255), (206, 117, 206)),
            ("cyberpunk", 357, 1_000_437, (77, 33, 255), (255, 62, 255)),
            ("claymation", 192, 935_225, (63, 58, 255), (237, 108, 187)),
            ("shinkai", 301, 891_646, (56, 50, 255), (246, 94, 186))
        ]

        var buf1 = [UInt8](repeating: 0, count: s.count)
        var buf2 = [UInt8](repeating: 0, count: s.count)
        Kuwahara.applyKuwaharaFilter(src: s, dst: &buf1, width: 48, height: 48, radius: 3)
        Kuwahara.applyKuwaharaFilter(src: buf1, dst: &buf2, width: 48, height: 48, radius: 2)

        for c in cases {
            guard let style = Styles.find(id: c.id) else {
                XCTFail("Missing style \(c.id)")
                continue
            }
            let edges = InkEdges.computeInkEdges(
                src: buf2,
                width: 48,
                height: 48,
                lineStrength: style.params.lineStrength,
                styleId: c.id
            )
            let edgeCount = edges.filter { $0 != 0 }.count
            XCTAssertEqual(c.edgePixels, edgeCount, "\(c.id) edgePixels")

            let result = StyleFilter.applyClassicFilters(
                src: s,
                width: 48,
                height: 48,
                styleId: c.id,
                lineStrength: style.params.lineStrength,
                saturation: style.params.saturation,
                brightness: style.params.brightness
            )
            assertSumNear(c.sum, rgbSum(result), c.id)
            assertRgbNear(c.p10, pixelRgb(result, width: 48, x: 10, y: 10), "\(c.id) (10,10)")
            assertRgbNear(c.p30, pixelRgb(result, width: 48, x: 30, y: 20), "\(c.id) (30,20)")
        }
    }

    func testColorBoostMatchesGolden() {
        let s = makeSyntheticImage()

        let anime = ColorBoost.applyCartoonColorBoost(rgba: s, width: 48, height: 48, styleId: "anime")
        assertSumNear(995_566, rgbSum(anime), "boost anime")
        assertRgbNear((85, 105, 255), pixelRgb(anime, width: 48, x: 10, y: 10), "boost anime (10,10)")
        assertRgbNear((255, 78, 173), pixelRgb(anime, width: 48, x: 30, y: 20), "boost anime (30,20)")

        let poster = ColorBoost.applyCartoonColorBoost(rgba: s, width: 48, height: 48, styleId: "game_poster")
        assertSumNear(955_194, rgbSum(poster), "boost game_poster")
        assertRgbNear((70, 100, 255), pixelRgb(poster, width: 48, x: 10, y: 10), "boost game_poster (10,10)")
        assertRgbNear((255, 71, 172), pixelRgb(poster, width: 48, x: 30, y: 20), "boost game_poster (30,20)")

        let pixar = ColorBoost.applyCartoonColorBoost(rgba: s, width: 48, height: 48, styleId: "pixar3d")
        assertSumNear(951_351, rgbSum(pixar), "boost pixar3d")
        assertRgbNear((76, 102, 255), pixelRgb(pixar, width: 48, x: 10, y: 10), "boost pixar3d (10,10)")
        assertRgbNear((239, 80, 167), pixelRgb(pixar, width: 48, x: 30, y: 20), "boost pixar3d (30,20)")
    }

    func testCaricatureWarpMatchesGolden() {
        let s = makeSyntheticImage()
        let l = FaceLandmarks(
            detected: true,
            boundingBox: BoundingBox(x: 12, y: 8, width: 24, height: 30),
            leftEye: Point2D(x: 19, y: 19),
            rightEye: Point2D(x: 29, y: 19),
            noseTip: Point2D(x: 24, y: 26),
            mouthCenter: Point2D(x: 24, y: 31),
            chin: Point2D(x: 24, y: 37),
            forehead: Point2D(x: 24, y: 10),
            angleDeg: 0,
            confidence: 0.96
        )

        let w1 = CaricatureWarp.applyCaricatureWarp(srcPixels: s, width: 48, height: 48, warpFactor: 0.65, chinTaper: 0.45, eyeMagnify: 0.35, landmarks: nil)
        assertSumNear(917_433, rgbSum(w1), "warp1")
        assertRgbNear((179, 219, 180), pixelRgb(w1, width: 48, x: 24, y: 20), "warp1 (24,20)")
        assertRgbNear((86, 115, 222), pixelRgb(w1, width: 48, x: 10, y: 10), "warp1 (10,10)")

        let w2 = CaricatureWarp.applyCaricatureWarp(srcPixels: s, width: 48, height: 48, warpFactor: 0.2, chinTaper: 0.2, eyeMagnify: 0.2, landmarks: nil)
        assertSumNear(910_365, rgbSum(w2), "warp2")
        assertRgbNear((179, 221, 179), pixelRgb(w2, width: 48, x: 24, y: 20), "warp2 (24,20)")
        assertRgbNear((82, 104, 224), pixelRgb(w2, width: 48, x: 10, y: 10), "warp2 (10,10)")

        let w3 = CaricatureWarp.applyCaricatureWarp(srcPixels: s, width: 48, height: 48, warpFactor: 0.65, chinTaper: 0.45, eyeMagnify: 0.35, landmarks: l)
        assertSumNear(912_320, rgbSum(w3), "warp3")
        assertRgbNear((179, 220, 179), pixelRgb(w3, width: 48, x: 24, y: 20), "warp3 (24,20)")
        assertRgbNear((83, 107, 224), pixelRgb(w3, width: 48, x: 10, y: 10), "warp3 (10,10)")

        let w4 = CaricatureWarp.applyCaricatureWarp(srcPixels: s, width: 48, height: 48, warpFactor: 0.15, chinTaper: 0.0, eyeMagnify: 0.3, landmarks: l)
        assertSumNear(908_840, rgbSum(w4), "warp4")
        assertRgbNear((180, 223, 179), pixelRgb(w4, width: 48, x: 24, y: 20), "warp4 (24,20)")
        assertRgbNear((81, 102, 225), pixelRgb(w4, width: 48, x: 10, y: 10), "warp4 (10,10)")
    }

    func testTensorPreprocessMatchesGolden() {
        let s48x36 = makeSyntheticImage(width: 48, height: 36)

        let nhwc = TensorIO.preprocessImage(rgba: s48x36, width: 48, height: 36, targetSize: 16, layout: .nhwc)
        XCTAssertEqual([1, 16, 16, 3], nhwc.dims)
        let sumNhwc: Double = nhwc.data.reduce(0.0) { (acc: Double, val: Float) -> Double in
            acc + Double(val)
        }
        XCTAssertEqual(10.917647, sumNhwc, accuracy: 1e-4)
        XCTAssertEqual(-1.0, nhwc.data[0], accuracy: 1e-5)
        XCTAssertEqual(-1.0, nhwc.data[1], accuracy: 1e-5)
        XCTAssertEqual(1.0, nhwc.data[2], accuracy: 1e-5)
        let p75 = (5 * 16 + 7) * 3
        XCTAssertEqual(0.088235, nhwc.data[p75], accuracy: 1e-5)
        XCTAssertEqual(0.852941, nhwc.data[p75 + 1], accuracy: 1e-5)
        XCTAssertEqual(-0.147059, nhwc.data[nhwc.data.count - 1], accuracy: 1e-5)

        let nchw = TensorIO.preprocessImage(rgba: s48x36, width: 48, height: 36, targetSize: 16, layout: .nchw)
        XCTAssertEqual([1, 3, 16, 16], nchw.dims)
        let sumNchw: Double = nchw.data.reduce(0.0) { (acc: Double, val: Float) -> Double in
            acc + Double(val)
        }
        XCTAssertEqual(10.917647, sumNchw, accuracy: 1e-4)
        let chSize = 16 * 16
        XCTAssertEqual(-1.0, nchw.data[0], accuracy: 1e-5)
        XCTAssertEqual(-1.0, nchw.data[chSize], accuracy: 1e-5)
        XCTAssertEqual(1.0, nchw.data[2 * chSize], accuracy: 1e-5)
        XCTAssertEqual(0.088235, nchw.data[0 * chSize + 5 * 16 + 7], accuracy: 1e-5)
        XCTAssertEqual(0.852941, nchw.data[1 * chSize + 5 * 16 + 7], accuracy: 1e-5)
        XCTAssertEqual(-0.147059, nchw.data[3 * chSize - 1], accuracy: 1e-5)
    }

    func testTensorPostprocessMatchesGolden() {
        let count1: Int = 48
        var t: [Float] = (0..<count1).map { (i: Int) -> Float in
            let modVal: Int = (i * 37) % 200
            return Float(modVal) / 100.0 - 1.0
        }
        t[5] = 3.5
        t[10] = -3.2
        t[20] = 130.0

        let out1 = TensorIO.postprocessOutput(outputData: t, dims: [1, 4, 4, 3], origWidth: 6, origHeight: 5)
        assertSumNear(10_410, rgbSum(out1), "postprocess nhwc")
        XCTAssertEqual(0, out1[0])
        XCTAssertEqual(47, out1[1])
        XCTAssertEqual(94, out1[2])
        XCTAssertEqual(255, out1[3])
        XCTAssertEqual(94, out1[4])
        XCTAssertEqual(142, out1[5])
        XCTAssertEqual(255, out1[6])
        XCTAssertEqual(255, out1[7])
        let last = out1.count - 4
        XCTAssertEqual(83, out1[last])
        XCTAssertEqual(130, out1[last + 1])
        XCTAssertEqual(177, out1[last + 2])
        XCTAssertEqual(255, out1[last + 3])

        let count2: Int = 48
        let t2: [Float] = (0..<count2).map { (i: Int) -> Float in
            let modVal: Int = (i * 53) % 200
            return Float(modVal) / 100.0 - 1.0
        }
        let out2 = TensorIO.postprocessOutput(outputData: t2, dims: [1, 3, 4, 4], origWidth: 6, origHeight: 5)
        assertSumNear(11_077, rgbSum(out2), "postprocess nchw")
        XCTAssertEqual(0, out2[0])
        XCTAssertEqual(61, out2[1])
        XCTAssertEqual(122, out2[2])
        XCTAssertEqual(255, out2[3])
        XCTAssertEqual(45, out2[4])
        XCTAssertEqual(106, out2[5])
        XCTAssertEqual(167, out2[6])
        XCTAssertEqual(255, out2[7])
    }

    func testLandmarksRulesMatchGolden() {
        let angle = Landmarks.computeEyeAngleDeg(leftEye: Point2D(x: 19, y: 19), rightEye: Point2D(x: 29, y: 22))
        XCTAssertEqual(16.7, angle, accuracy: 1e-6)

        let filled = Landmarks.fillMissingLandmarks(bbox: BoundingBox(x: 10, y: 20, width: 100, height: 120))
        XCTAssertEqual(45.0, filled.leftEye.x, accuracy: 1e-6)
        XCTAssertEqual(64.4, filled.leftEye.y, accuracy: 1e-6)
        XCTAssertEqual(75.0, filled.rightEye.x, accuracy: 1e-6)
        XCTAssertEqual(64.4, filled.rightEye.y, accuracy: 1e-6)
        XCTAssertEqual(60.0, filled.chin.x, accuracy: 1e-6)
        XCTAssertEqual(134.0, filled.chin.y, accuracy: 1e-6)
        XCTAssertEqual(60.0, filled.forehead.x, accuracy: 1e-6)
        XCTAssertEqual(29.6, filled.forehead.y, accuracy: 1e-6)
        XCTAssertEqual(0.96, filled.confidence, accuracy: 1e-6)

        let s = makeSyntheticImage()
        let heuristic = Landmarks.estimateFacialGeometry(rgba: s, width: 48, height: 48)
        XCTAssertTrue(heuristic.detected)
        XCTAssertGreaterThan(heuristic.confidence, 0.0)
    }

    func testStyleFilterAndTuningDefaultsMatchGolden() {
        XCTAssertEqual(["anime", "pixar3d"], Styles.filter(byCategory: "Trending").map { $0.id })
        XCTAssertEqual(["anime", "shinkai"], Styles.filter(byCategory: "Anime").map { $0.id })
        XCTAssertEqual(["action_figure"], Styles.filter(byCategory: "Collectible").map { $0.id })
        XCTAssertEqual(11, Styles.filter(byCategory: "All").count)

        let defaults = TuningParams()
        XCTAssertEqual(0.2, defaults.warpFactor)
        XCTAssertEqual(0.2, defaults.chinTaper)
        XCTAssertEqual(0.2, defaults.eyeMagnify)
        XCTAssertEqual(0.75, defaults.lineStrength)
        XCTAssertEqual(1.35, defaults.saturation)
        XCTAssertEqual(1.05, defaults.brightness)
        XCTAssertTrue(defaults.enableFaceAlign)
        XCTAssertFalse(defaults.showLandmarks)
        XCTAssertTrue(defaults.overlayPosterBadge)
        XCTAssertTrue(defaults.overlayActionBox)
    }
}

