package com.cartoonify.core

import kotlin.math.floor
import kotlin.math.min

object ColorGrading {
    fun applyStyleColorGrading(
        dst: ByteArray,
        width: Int,
        height: Int,
        styleId: String,
        saturation: Double,
        brightness: Double,
        edgeMask: ByteArray
    ) {
        val quantSteps = when (styleId) {
            "anime", "game_poster" -> 6
            "comic_book" -> 4
            else -> 12
        }
        val stepSize = 255.0 / quantSteps

        val pixelCount = width * height
        for (i in 0 until pixelCount) {
            val idx = i * 4
            var r = ubyte(dst[idx]).toDouble()
            var g = ubyte(dst[idx + 1]).toDouble()
            var b = ubyte(dst[idx + 2]).toDouble()

            if (quantSteps < 12) {
                r = floor(r / stepSize + 0.5) * stepSize
                g = floor(g / stepSize + 0.5) * stepSize
                b = floor(b / stepSize + 0.5) * stepSize
            }

            val gray = 0.299 * r + 0.587 * g + 0.114 * b
            r = gray + (r - gray) * saturation
            g = gray + (g - gray) * saturation
            b = gray + (b - gray) * saturation

            r *= brightness
            g *= brightness
            b *= brightness

            when (styleId) {
                "anime" -> {
                    r = r * 1.05 + 8.0
                    b = b * 0.96 + 4.0
                }
                "caricature" -> {
                    r = r * 1.04 + 10.0
                    g = g * 0.98 + 4.0
                    b *= 0.88
                }
                "pixar3d" -> {
                    r = min(255.0, r * 1.08 + 12.0)
                    g = min(255.0, g * 1.05 + 8.0)
                }
                "game_poster" -> {
                    r = min(255.0, r * 1.15)
                    g = min(255.0, g * 1.05)
                    b = min(255.0, b * 0.95)
                }
                "street_art" -> {
                    if (r > 150.0) r = min(255.0, r * 1.2)
                    if (b > 120.0) b = min(255.0, b * 1.25)
                }
                "cyberpunk" -> {
                    r = min(255.0, r * 1.2 + 20.0)
                    b = min(255.0, b * 1.35 + 30.0)
                    g *= 0.8
                }
            }

            val edge = ubyte(edgeMask[i])
            if (edge > 0) {
                val inkAlpha = edge / 255.0
                val inkR: Double
                val inkG: Double
                val inkB: Double
                when (styleId) {
                    "cyberpunk" -> {
                        inkR = 0.0; inkG = 242.0; inkB = 254.0
                    }
                    "street_art" -> {
                        inkR = 15.0; inkG = 15.0; inkB = 25.0
                    }
                    else -> {
                        inkR = 25.0; inkG = 20.0; inkB = 30.0
                    }
                }
                r = r * (1.0 - inkAlpha) + inkR * inkAlpha
                g = g * (1.0 - inkAlpha) + inkG * inkAlpha
                b = b * (1.0 - inkAlpha) + inkB * inkAlpha
            }

            dst[idx] = clampByte(jsRound(r))
            dst[idx + 1] = clampByte(jsRound(g))
            dst[idx + 2] = clampByte(jsRound(b))
        }
    }
}

