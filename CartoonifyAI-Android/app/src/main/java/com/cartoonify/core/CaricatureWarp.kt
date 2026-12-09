package com.cartoonify.core

import kotlin.math.floor
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.sqrt

object CaricatureWarp {
    fun applyCaricatureWarp(
        srcPixels: ByteArray,
        width: Int,
        height: Int,
        warpFactor: Double = 0.5,
        chinTaper: Double = 0.35,
        eyeMagnify: Double = 0.25,
        landmarks: FaceLandmarks? = null
    ): ByteArray {
        if (warpFactor == 0.0 && chinTaper == 0.0 && eyeMagnify == 0.0) {
            return srcPixels.copyOf()
        }

        val outPixels = ByteArray(width * height * 4)

        val headCx: Double
        val headCy: Double
        val headRadius: Double
        val chinCx: Double
        val chinCy: Double
        val chinRadius: Double
        val leftEyeX: Double
        val leftEyeY: Double
        val rightEyeX: Double
        val rightEyeY: Double
        val eyeRadius: Double

        if (landmarks != null && landmarks.detected) {
            val bbox = landmarks.boundingBox
            headCx = (landmarks.leftEye.x + landmarks.rightEye.x) / 2.0
            headCy = bbox.y + bbox.height * 0.38
            headRadius = max(bbox.width, bbox.height) * 0.68

            chinCx = landmarks.chin.x
            chinCy = landmarks.chin.y
            chinRadius = bbox.width * 0.55

            leftEyeX = landmarks.leftEye.x
            leftEyeY = landmarks.leftEye.y
            rightEyeX = landmarks.rightEye.x
            rightEyeY = landmarks.rightEye.y
            eyeRadius = hypot(rightEyeX - leftEyeX, rightEyeY - leftEyeY) * 0.45
        } else {
            val minDim = min(width, height).toDouble()
            headCx = width * 0.5
            headCy = height * 0.42
            headRadius = minDim * 0.48

            chinCx = width * 0.5
            chinCy = height * 0.72
            chinRadius = minDim * 0.42

            leftEyeX = width * 0.40
            leftEyeY = height * 0.39
            rightEyeX = width * 0.60
            rightEyeY = height * 0.39
            eyeRadius = minDim * 0.16
        }

        for (y in 0 until height) {
            for (x in 0 until width) {
                var srcX = x.toDouble()
                var srcY = y.toDouble()

                if (warpFactor > 0.0) {
                    val dx = srcX - headCx
                    val dy = srcY - headCy
                    val dist = sqrt(dx * dx + dy * dy)
                    if (dist < headRadius) {
                        val normDist = dist / headRadius
                        val strength = warpFactor * 0.48 * (1.0 - normDist * normDist).pow(2.0)
                        val factor = 1.0 - strength
                        srcX = headCx + dx * factor
                        srcY = headCy + dy * factor
                    }
                }

                if (chinTaper > 0.0) {
                    val cdx = srcX - chinCx
                    val cdy = srcY - chinCy
                    val cDist = sqrt(cdx * cdx + cdy * cdy)
                    if (cDist < chinRadius && srcY > headCy) {
                        val normCDist = cDist / chinRadius
                        val taperStrength = chinTaper * 0.42 * (1.0 - normCDist).pow(2.0)
                        val factor = 1.0 + taperStrength
                        srcX = chinCx + cdx * factor
                        srcY = chinCy + cdy * factor
                    }
                }

                if (eyeMagnify > 0.0) {
                    val ldx = srcX - leftEyeX
                    val ldy = srcY - leftEyeY
                    val lDist = sqrt(ldx * ldx + ldy * ldy)
                    if (lDist < eyeRadius) {
                        val normL = lDist / eyeRadius
                        val eyeStrength = eyeMagnify * 0.38 * (1.0 - normL * normL).pow(2.0)
                        srcX = leftEyeX + ldx * (1.0 - eyeStrength)
                        srcY = leftEyeY + ldy * (1.0 - eyeStrength)
                    } else {
                        val rdx = srcX - rightEyeX
                        val rdy = srcY - rightEyeY
                        val rDist = sqrt(rdx * rdx + rdy * rdy)
                        if (rDist < eyeRadius) {
                            val normR = rDist / eyeRadius
                            val eyeStrength = eyeMagnify * 0.38 * (1.0 - normR * normR).pow(2.0)
                            srcX = rightEyeX + rdx * (1.0 - eyeStrength)
                            srcY = rightEyeY + rdy * (1.0 - eyeStrength)
                        }
                    }
                }

                sampleBilinear(srcPixels, width, height, srcX, srcY, outPixels, (y * width + x) * 4)
            }
        }

        return outPixels
    }

    private fun sampleBilinear(
        pixels: ByteArray,
        width: Int,
        height: Int,
        xIn: Double,
        yIn: Double,
        outPixels: ByteArray,
        outIdx: Int
    ) {
        var x = xIn
        var y = yIn
        if (x < 0.0) x = 0.0
        if (x >= width - 1.0) x = width - 1.001
        if (y < 0.0) y = 0.0
        if (y >= height - 1.0) y = height - 1.001

        val x0 = floor(x).toInt()
        val x1 = x0 + 1
        val y0 = floor(y).toInt()
        val y1 = y0 + 1

        val wx = x - x0
        val wy = y - y0

        val idx00 = (y0 * width + x0) * 4
        val idx10 = (y0 * width + x1) * 4
        val idx01 = (y1 * width + x0) * 4
        val idx11 = (y1 * width + x1) * 4

        for (c in 0 until 4) {
            val top = ubyte(pixels[idx00 + c]) * (1.0 - wx) + ubyte(pixels[idx10 + c]) * wx
            val bottom = ubyte(pixels[idx01 + c]) * (1.0 - wx) + ubyte(pixels[idx11 + c]) * wx
            outPixels[outIdx + c] = clampByte(jsRound(top * (1.0 - wy) + bottom * wy))
        }
    }
}

