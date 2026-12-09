package com.cartoonify.core

import kotlin.math.max
import kotlin.math.min

object Kuwahara {
    fun applyKuwaharaFilter(
        src: ByteArray,
        dst: ByteArray,
        width: Int,
        height: Int,
        radius: Int = 3
    ) {
        val r = radius
        for (y in 0 until height) {
            val yMin = max(0, y - r)
            val yMax = min(height - 1, y + r)
            for (x in 0 until width) {
                val xMin = max(0, x - r)
                val xMax = min(width - 1, x + r)

                var minVar = Double.POSITIVE_INFINITY
                val centerIdx = (y * width + x) * 4
                var bestR = ubyte(src[centerIdx]).toDouble()
                var bestG = ubyte(src[centerIdx + 1]).toDouble()
                var bestB = ubyte(src[centerIdx + 2]).toDouble()

                for (q in 0 until 4) {
                    val x0: Int
                    val x1: Int
                    val y0: Int
                    val y1: Int
                    when (q) {
                        0 -> { x0 = xMin; x1 = x; y0 = yMin; y1 = y }
                        1 -> { x0 = x; x1 = xMax; y0 = yMin; y1 = y }
                        2 -> { x0 = xMin; x1 = x; y0 = y; y1 = yMax }
                        else -> { x0 = x; x1 = xMax; y0 = y; y1 = yMax }
                    }

                    var sumR = 0.0
                    var sumG = 0.0
                    var sumB = 0.0
                    var sumSqR = 0.0
                    var sumSqG = 0.0
                    var sumSqB = 0.0
                    var count = 0

                    for (qy in y0..y1) {
                        val rowOffset = qy * width
                        for (qx in x0..x1) {
                            val idx = (rowOffset + qx) * 4
                            val pr = ubyte(src[idx]).toDouble()
                            val pg = ubyte(src[idx + 1]).toDouble()
                            val pb = ubyte(src[idx + 2]).toDouble()
                            sumR += pr
                            sumG += pg
                            sumB += pb
                            sumSqR += pr * pr
                            sumSqG += pg * pg
                            sumSqB += pb * pb
                            count++
                        }
                    }

                    if (count > 0) {
                        val mR = sumR / count
                        val mG = sumG / count
                        val mB = sumB / count
                        val totalVar = (sumSqR - count * mR * mR) +
                            (sumSqG - count * mG * mG) +
                            (sumSqB - count * mB * mB)
                        if (totalVar < minVar) {
                            minVar = totalVar
                            bestR = mR
                            bestG = mG
                            bestB = mB
                        }
                    }
                }

                dst[centerIdx] = clampByte(jsRound(bestR))
                dst[centerIdx + 1] = clampByte(jsRound(bestG))
                dst[centerIdx + 2] = clampByte(jsRound(bestB))
                dst[centerIdx + 3] = src[centerIdx + 3]
            }
        }
    }
}

