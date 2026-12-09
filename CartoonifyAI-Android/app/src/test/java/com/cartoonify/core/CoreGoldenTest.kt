package com.cartoonify.core

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import kotlin.math.abs

class CoreGoldenTest {

    private fun makeSyntheticImage(width: Int = 48, height: Int = 48): ByteArray {
        val rgba = ByteArray(width * height * 4)
        for (y in 0 until height) {
            for (x in 0 until width) {
                val idx = (y * width + x) * 4
                rgba[idx] = ((x * 5 + y * 3) % 256).toByte()
                rgba[idx + 1] = ((x * y) % 256).toByte()
                rgba[idx + 2] = ((255 - 4 * x + y) and 0xFF).toByte()
                rgba[idx + 3] = 255.toByte()
            }
        }
        return rgba
    }

    private fun rgbSum(rgba: ByteArray): Long {
        var sum = 0L
        var i = 0
        while (i < rgba.size) {
            sum += (rgba[i].toInt() and 0xFF)
            sum += (rgba[i + 1].toInt() and 0xFF)
            sum += (rgba[i + 2].toInt() and 0xFF)
            i += 4
        }
        return sum
    }

    private fun pixelRgb(rgba: ByteArray, width: Int, x: Int, y: Int): Triple<Int, Int, Int> {
        val idx = (y * width + x) * 4
        return Triple(
            rgba[idx].toInt() and 0xFF,
            rgba[idx + 1].toInt() and 0xFF,
            rgba[idx + 2].toInt() and 0xFF
        )
    }

    private fun assertRgbNear(expected: Triple<Int, Int, Int>, actual: Triple<Int, Int, Int>, label: String) {
        assertTrue("$label R: expected ${expected.first}, got ${actual.first}", abs(expected.first - actual.first) <= 1)
        assertTrue("$label G: expected ${expected.second}, got ${actual.second}", abs(expected.second - actual.second) <= 1)
        assertTrue("$label B: expected ${expected.third}, got ${actual.third}", abs(expected.third - actual.third) <= 1)
    }

    private fun assertSumNear(expected: Long, actual: Long, label: String) {
        val tol = expected * 0.001
        assertTrue("$label sum: expected $expected, got $actual", abs(expected - actual) <= tol)
    }

    @Test
    fun syntheticImageMatchesGolden() {
        val s = makeSyntheticImage()
        assertEquals(907712L, rgbSum(s))
        assertEquals(Triple(80, 100, 225), pixelRgb(s, 48, 10, 10))
    }

    @Test
    fun kuwaharaRadius3MatchesGolden() {
        val s = makeSyntheticImage()
        val dst = ByteArray(s.size)
        Kuwahara.applyKuwaharaFilter(s, dst, 48, 48, 3)
        assertSumNear(878688L, rgbSum(dst), "kuwahara_r3")
        assertRgbNear(Triple(68, 72, 230), pixelRgb(dst, 48, 10, 10), "kuwahara_r3 (10,10)")
    }

    @Test
    fun classicPipelineAll11StylesMatchGolden() {
        val s = makeSyntheticImage()
        data class Expected(
            val id: String,
            val edgePixels: Int,
            val sum: Long,
            val p10: Triple<Int, Int, Int>,
            val p30: Triple<Int, Int, Int>
        )

        val cases = listOf(
            Expected("cartoon_avatar", 393, 867539L, Triple(57, 51, 255), Triple(240, 95, 183)),
            Expected("anime", 301, 926312L, Triple(49, 39, 255), Triple(255, 74, 194)),
            Expected("caricature", 455, 825974L, Triple(70, 56, 237), Triple(242, 100, 153)),
            Expected("pixar3d", 197, 1013426L, Triple(79, 68, 255), Triple(255, 119, 193)),
            Expected("game_poster", 393, 866010L, Triple(39, 35, 255), Triple(255, 67, 177)),
            Expected("street_art", 511, 905505L, Triple(54, 48, 255), Triple(255, 89, 234)),
            Expected("action_figure", 246, 896845L, Triple(58, 53, 255), Triple(239, 98, 184)),
            Expected("comic_book", 511, 821671L, Triple(55, 55, 255), Triple(206, 117, 206)),
            Expected("cyberpunk", 357, 1000437L, Triple(77, 33, 255), Triple(255, 62, 255)),
            Expected("claymation", 192, 935225L, Triple(63, 58, 255), Triple(237, 108, 187)),
            Expected("shinkai", 301, 891646L, Triple(56, 50, 255), Triple(246, 94, 186))
        )

        val buf1 = ByteArray(s.size)
        val buf2 = ByteArray(s.size)
        Kuwahara.applyKuwaharaFilter(s, buf1, 48, 48, 3)
        Kuwahara.applyKuwaharaFilter(buf1, buf2, 48, 48, 2)

        for (c in cases) {
            val style = Styles.findById(c.id)!!
            val edges = InkEdges.computeInkEdges(buf2, 48, 48, style.params.lineStrength.toDouble(), c.id)
            val edgeCount = edges.count { (it.toInt() and 0xFF) != 0 }
            assertEquals("${c.id} edgePixels", c.edgePixels, edgeCount)

            val result = StyleFilter.applyClassicFilters(
                s, 48, 48, c.id,
                style.params.lineStrength.toDouble(),
                style.params.saturation.toDouble(),
                style.params.brightness.toDouble()
            )
            assertSumNear(c.sum, rgbSum(result), c.id)
            assertRgbNear(c.p10, pixelRgb(result, 48, 10, 10), "${c.id} (10,10)")
            assertRgbNear(c.p30, pixelRgb(result, 48, 30, 20), "${c.id} (30,20)")
        }
    }

    @Test
    fun colorBoostMatchesGolden() {
        val s = makeSyntheticImage()

        val anime = ColorBoost.applyCartoonColorBoost(s, 48, 48, "anime")
        assertSumNear(995566L, rgbSum(anime), "boost anime")
        assertRgbNear(Triple(85, 105, 255), pixelRgb(anime, 48, 10, 10), "boost anime (10,10)")
        assertRgbNear(Triple(255, 78, 173), pixelRgb(anime, 48, 30, 20), "boost anime (30,20)")

        val poster = ColorBoost.applyCartoonColorBoost(s, 48, 48, "game_poster")
        assertSumNear(955194L, rgbSum(poster), "boost game_poster")
        assertRgbNear(Triple(70, 100, 255), pixelRgb(poster, 48, 10, 10), "boost game_poster (10,10)")
        assertRgbNear(Triple(255, 71, 172), pixelRgb(poster, 48, 30, 20), "boost game_poster (30,20)")

        val pixar = ColorBoost.applyCartoonColorBoost(s, 48, 48, "pixar3d")
        assertSumNear(951351L, rgbSum(pixar), "boost pixar3d")
        assertRgbNear(Triple(76, 102, 255), pixelRgb(pixar, 48, 10, 10), "boost pixar3d (10,10)")
        assertRgbNear(Triple(239, 80, 167), pixelRgb(pixar, 48, 30, 20), "boost pixar3d (30,20)")
    }

    @Test
    fun caricatureWarpMatchesGolden() {
        val s = makeSyntheticImage()
        val l = FaceLandmarks(
            detected = true,
            boundingBox = BoundingBox(12.0, 8.0, 24.0, 30.0),
            leftEye = Point2D(19.0, 19.0),
            rightEye = Point2D(29.0, 19.0),
            noseTip = Point2D(24.0, 26.0),
            mouthCenter = Point2D(24.0, 31.0),
            chin = Point2D(24.0, 37.0),
            forehead = Point2D(24.0, 10.0),
            angleDeg = 0.0,
            confidence = 0.96
        )

        val w1 = CaricatureWarp.applyCaricatureWarp(s, 48, 48, 0.65, 0.45, 0.35, null)
        assertSumNear(917433L, rgbSum(w1), "warp1")
        assertRgbNear(Triple(179, 219, 180), pixelRgb(w1, 48, 24, 20), "warp1 (24,20)")
        assertRgbNear(Triple(86, 115, 222), pixelRgb(w1, 48, 10, 10), "warp1 (10,10)")

        val w2 = CaricatureWarp.applyCaricatureWarp(s, 48, 48, 0.2, 0.2, 0.2, null)
        assertSumNear(910365L, rgbSum(w2), "warp2")
        assertRgbNear(Triple(179, 221, 179), pixelRgb(w2, 48, 24, 20), "warp2 (24,20)")
        assertRgbNear(Triple(82, 104, 224), pixelRgb(w2, 48, 10, 10), "warp2 (10,10)")

        val w3 = CaricatureWarp.applyCaricatureWarp(s, 48, 48, 0.65, 0.45, 0.35, l)
        assertSumNear(912320L, rgbSum(w3), "warp3")
        assertRgbNear(Triple(179, 220, 179), pixelRgb(w3, 48, 24, 20), "warp3 (24,20)")
        assertRgbNear(Triple(83, 107, 224), pixelRgb(w3, 48, 10, 10), "warp3 (10,10)")

        val w4 = CaricatureWarp.applyCaricatureWarp(s, 48, 48, 0.15, 0.0, 0.3, l)
        assertSumNear(908840L, rgbSum(w4), "warp4")
        assertRgbNear(Triple(180, 223, 179), pixelRgb(w4, 48, 24, 20), "warp4 (24,20)")
        assertRgbNear(Triple(81, 102, 225), pixelRgb(w4, 48, 10, 10), "warp4 (10,10)")
    }

    @Test
    fun tensorPreprocessMatchesGolden() {
        val s48x36 = makeSyntheticImage(48, 36)

        val nhwc = TensorIO.preprocessImage(s48x36, 48, 36, 16, TensorLayout.NHWC)
        assertArrayEquals(intArrayOf(1, 16, 16, 3), nhwc.dims)
        val sumNhwc = nhwc.data.sumOf { it.toDouble() }
        assertEquals(10.917647, sumNhwc, 1e-4)
        assertEquals(-1.0f, nhwc.data[0], 1e-5f)
        assertEquals(-1.0f, nhwc.data[1], 1e-5f)
        assertEquals(1.0f, nhwc.data[2], 1e-5f)
        val p75 = (5 * 16 + 7) * 3
        assertEquals(0.088235f, nhwc.data[p75], 1e-5f)
        assertEquals(0.852941f, nhwc.data[p75 + 1], 1e-5f)
        assertEquals(-0.147059f, nhwc.data[nhwc.data.size - 1], 1e-5f)

        val nchw = TensorIO.preprocessImage(s48x36, 48, 36, 16, TensorLayout.NCHW)
        assertArrayEquals(intArrayOf(1, 3, 16, 16), nchw.dims)
        val sumNchw = nchw.data.sumOf { it.toDouble() }
        assertEquals(10.917647, sumNchw, 1e-4)
        val chSize = 16 * 16
        assertEquals(-1.0f, nchw.data[0], 1e-5f)
        assertEquals(-1.0f, nchw.data[chSize], 1e-5f)
        assertEquals(1.0f, nchw.data[2 * chSize], 1e-5f)
        assertEquals(0.088235f, nchw.data[0 * chSize + 5 * 16 + 7], 1e-5f)
        assertEquals(0.852941f, nchw.data[1 * chSize + 5 * 16 + 7], 1e-5f)
        assertEquals(-0.147059f, nchw.data[3 * chSize - 1], 1e-5f)
    }

    @Test
    fun tensorPostprocessMatchesGolden() {
        val t = FloatArray(1 * 4 * 4 * 3) { i -> ((i * 37) % 200) / 100.0f - 1.0f }
        t[5] = 3.5f
        t[10] = -3.2f
        t[20] = 130.0f

        val out1 = TensorIO.postprocessOutput(t, intArrayOf(1, 4, 4, 3), 6, 5)
        assertSumNear(10410L, rgbSum(out1), "postprocess nhwc")
        assertEquals(0, out1[0].toInt() and 0xFF)
        assertEquals(47, out1[1].toInt() and 0xFF)
        assertEquals(94, out1[2].toInt() and 0xFF)
        assertEquals(255, out1[3].toInt() and 0xFF)
        assertEquals(94, out1[4].toInt() and 0xFF)
        assertEquals(142, out1[5].toInt() and 0xFF)
        assertEquals(255, out1[6].toInt() and 0xFF)
        assertEquals(255, out1[7].toInt() and 0xFF)
        val last = out1.size - 4
        assertEquals(83, out1[last].toInt() and 0xFF)
        assertEquals(130, out1[last + 1].toInt() and 0xFF)
        assertEquals(177, out1[last + 2].toInt() and 0xFF)
        assertEquals(255, out1[last + 3].toInt() and 0xFF)

        val t2 = FloatArray(1 * 3 * 4 * 4) { i -> ((i * 53) % 200) / 100.0f - 1.0f }
        val out2 = TensorIO.postprocessOutput(t2, intArrayOf(1, 3, 4, 4), 6, 5)
        assertSumNear(11077L, rgbSum(out2), "postprocess nchw")
        assertEquals(0, out2[0].toInt() and 0xFF)
        assertEquals(61, out2[1].toInt() and 0xFF)
        assertEquals(122, out2[2].toInt() and 0xFF)
        assertEquals(255, out2[3].toInt() and 0xFF)
        assertEquals(45, out2[4].toInt() and 0xFF)
        assertEquals(106, out2[5].toInt() and 0xFF)
        assertEquals(167, out2[6].toInt() and 0xFF)
        assertEquals(255, out2[7].toInt() and 0xFF)
    }

    @Test
    fun landmarksRulesMatchGolden() {
        val angle = Landmarks.computeEyeAngleDeg(Point2D(19.0, 19.0), Point2D(29.0, 22.0))
        assertEquals(16.7, angle, 1e-6)

        val filled = Landmarks.fillMissingLandmarks(BoundingBox(10.0, 20.0, 100.0, 120.0))
        assertEquals(45.0, filled.leftEye.x, 1e-6)
        assertEquals(64.4, filled.leftEye.y, 1e-6)
        assertEquals(75.0, filled.rightEye.x, 1e-6)
        assertEquals(64.4, filled.rightEye.y, 1e-6)
        assertEquals(60.0, filled.chin.x, 1e-6)
        assertEquals(134.0, filled.chin.y, 1e-6)
        assertEquals(60.0, filled.forehead.x, 1e-6)
        assertEquals(29.6, filled.forehead.y, 1e-6)
        assertEquals(0.96, filled.confidence, 1e-6)

        val s = makeSyntheticImage()
        val heuristic = Landmarks.estimateFacialGeometry(s, 48, 48)
        assertTrue(heuristic.detected)
        assertTrue(heuristic.confidence > 0.0)
    }

    @Test
    fun styleFilterAndTuningDefaultsMatchGolden() {
        assertEquals(listOf("anime", "pixar3d"), Styles.filterByCategory("Trending").map { it.id })
        assertEquals(listOf("anime", "shinkai"), Styles.filterByCategory("Anime").map { it.id })
        assertEquals(listOf("action_figure"), Styles.filterByCategory("Collectible").map { it.id })
        assertEquals(11, Styles.filterByCategory("All").size)

        val defaults = TuningParams()
        assertEquals(0.2f, defaults.warpFactor)
        assertEquals(0.2f, defaults.chinTaper)
        assertEquals(0.2f, defaults.eyeMagnify)
        assertEquals(0.75f, defaults.lineStrength)
        assertEquals(1.35f, defaults.saturation)
        assertEquals(1.05f, defaults.brightness)
        assertTrue(defaults.enableFaceAlign)
        assertTrue(!defaults.showLandmarks)
        assertTrue(defaults.overlayPosterBadge)
        assertTrue(defaults.overlayActionBox)
    }
}

