package com.cartoonify.core

import kotlin.math.ceil
import kotlin.math.floor
import kotlin.math.max
import kotlin.math.min

enum class TensorLayout {
    NHWC,
    NCHW
}

data class PreprocessedTensor(
    val data: FloatArray,
    val dims: IntArray
)

object TensorIO {
    fun preprocessImage(
        rgba: ByteArray,
        width: Int,
        height: Int,
        targetSize: Int,
        layout: TensorLayout = TensorLayout.NHWC
    ): PreprocessedTensor = preprocessImage(rgba, width, height, targetSize, targetSize, layout)

    fun preprocessImage(
        rgba: ByteArray,
        width: Int,
        height: Int,
        targetWidth: Int,
        targetHeight: Int,
        layout: TensorLayout = TensorLayout.NHWC
    ): PreprocessedTensor {
        val isNCHW = layout == TensorLayout.NCHW
        val tensor = FloatArray(1 * 3 * targetHeight * targetWidth)

        val scaleX = width.toDouble() / targetWidth
        val scaleY = height.toDouble() / targetHeight
        val channelSize = targetHeight * targetWidth

        for (y in 0 until targetHeight) {
            for (x in 0 until targetWidth) {
                val srcX = x * scaleX
                val srcY = y * scaleY
                val x0 = floor(srcX).toInt()
                val y0 = floor(srcY).toInt()
                val x1 = min(x0 + 1, width - 1)
                val y1 = min(y0 + 1, height - 1)
                val wx = srcX - x0
                val wy = srcY - y0

                val i00 = (y0 * width + x0) * 4
                val i10 = (y0 * width + x1) * 4
                val i01 = (y1 * width + x0) * 4
                val i11 = (y1 * width + x1) * 4

                for (c in 0 until 3) {
                    val v = (ubyte(rgba[i00 + c]) * (1.0 - wx) + ubyte(rgba[i10 + c]) * wx) * (1.0 - wy) +
                        (ubyte(rgba[i01 + c]) * (1.0 - wx) + ubyte(rgba[i11 + c]) * wx) * wy
                    val norm = ((v / 127.5) - 1.0).toFloat()

                    if (isNCHW) {
                        tensor[c * channelSize + y * targetWidth + x] = norm
                    } else {
                        tensor[(y * targetWidth + x) * 3 + c] = norm
                    }
                }
            }
        }

        val dims = if (isNCHW) {
            intArrayOf(1, 3, targetHeight, targetWidth)
        } else {
            intArrayOf(1, targetHeight, targetWidth, 3)
        }
        return PreprocessedTensor(tensor, dims)
    }

    fun postprocessOutput(
        outputData: FloatArray,
        dims: IntArray,
        origWidth: Int,
        origHeight: Int
    ): ByteArray {
        val isNCHW = dims.size == 4 && dims[1] == 3
        val h = if (isNCHW) dims[2] else dims[1]
        val w = if (isNCHW) dims[3] else dims[2]
        val channelSize = h * w

        val rgbaOut = ByteArray(origWidth * origHeight * 4)
        val scaleX = w.toDouble() / origWidth
        val scaleY = h.toDouble() / origHeight

        for (y in 0 until origHeight) {
            for (x in 0 until origWidth) {
                val srcX = x * scaleX
                val srcY = y * scaleY
                val x0 = floor(srcX).toInt()
                val y0 = floor(srcY).toInt()
                val x1 = min(x0 + 1, w - 1)
                val y1 = min(y0 + 1, h - 1)
                val wx = srcX - x0
                val wy = srcY - y0

                val outIdx = (y * origWidth + x) * 4

                for (c in 0 until 3) {
                    val v00: Double
                    val v10: Double
                    val v01: Double
                    val v11: Double
                    if (isNCHW) {
                        val offset = c * channelSize
                        v00 = outputData[offset + y0 * w + x0].toDouble()
                        v10 = outputData[offset + y0 * w + x1].toDouble()
                        v01 = outputData[offset + y1 * w + x0].toDouble()
                        v11 = outputData[offset + y1 * w + x1].toDouble()
                    } else {
                        v00 = outputData[(y0 * w + x0) * 3 + c].toDouble()
                        v10 = outputData[(y0 * w + x1) * 3 + c].toDouble()
                        v01 = outputData[(y1 * w + x0) * 3 + c].toDouble()
                        v11 = outputData[(y1 * w + x1) * 3 + c].toDouble()
                    }

                    val v = (v00 * (1.0 - wx) + v10 * wx) * (1.0 - wy) +
                        (v01 * (1.0 - wx) + v11 * wx) * wy

                    val byteVal = if (v < 3.0 && v > -3.0) {
                        jsRound((v + 1.0) * 127.5)
                    } else {
                        jsRound(v)
                    }

                    rgbaOut[outIdx + c] = clampByte(byteVal)
                }
                rgbaOut[outIdx + 3] = 255.toByte()
            }
        }
        return rgbaOut
    }

    fun computeAspectPreservingSize(
        width: Int,
        height: Int,
        longSide: Int = 512,
        multipleOf: Int = 8
    ): Pair<Int, Int> {
        val maxSide = max(width, height).coerceAtLeast(1)
        val scale = longSide.toDouble() / maxSide
        val rawW = max(1, jsRound(width * scale))
        val rawH = max(1, jsRound(height * scale))
        val roundW = ceil(rawW.toDouble() / multipleOf).toInt() * multipleOf
        val roundH = ceil(rawH.toDouble() / multipleOf).toInt() * multipleOf
        return roundW to roundH
    }
}

