package com.cartoonify.core

import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

object InkEdges {
    fun computeInkEdges(
        src: ByteArray,
        width: Int,
        height: Int,
        lineStrength: Double,
        @Suppress("UNUSED_PARAMETER") styleId: String
    ): ByteArray {
        val edgeMask = ByteArray(width * height)
        val threshold = max(15.0, 60.0 - lineStrength * 40.0)

        for (y in 1 until height - 1) {
            for (x in 1 until width - 1) {
                val idxT = ((y - 1) * width + x) * 4
                val idxB = ((y + 1) * width + x) * 4
                val idxL = (y * width + (x - 1)) * 4
                val idxR = (y * width + (x + 1)) * 4

                val lumT = (ubyte(src[idxT]) * 299 + ubyte(src[idxT + 1]) * 587 + ubyte(src[idxT + 2]) * 114) / 1000.0
                val lumB = (ubyte(src[idxB]) * 299 + ubyte(src[idxB + 1]) * 587 + ubyte(src[idxB + 2]) * 114) / 1000.0
                val lumL = (ubyte(src[idxL]) * 299 + ubyte(src[idxL + 1]) * 587 + ubyte(src[idxL + 2]) * 114) / 1000.0
                val lumR = (ubyte(src[idxR]) * 299 + ubyte(src[idxR + 1]) * 587 + ubyte(src[idxR + 2]) * 114) / 1000.0

                val gx = lumR - lumL
                val gy = lumB - lumT
                val mag = sqrt(gx * gx + gy * gy)

                if (mag > threshold) {
                    val v = min(255, jsRound((mag / 100.0) * 255.0 * lineStrength))
                    edgeMask[y * width + x] = clampByte(v)
                }
            }
        }
        return edgeMask
    }
}

