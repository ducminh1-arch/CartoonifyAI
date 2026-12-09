package com.cartoonify.core

object ColorBoost {
    fun applyCartoonColorBoost(
        rgba: ByteArray,
        width: Int,
        height: Int,
        styleId: String
    ): ByteArray {
        val out = rgba.copyOf()
        val satBoost = when (styleId) {
            "game_poster" -> 1.45
            "anime" -> 1.35
            else -> 1.25
        }
        val brightBoost = if (styleId == "anime") 1.08 else 1.04

        val totalBytes = width * height * 4
        var i = 0
        while (i < totalBytes) {
            var r = ubyte(out[i]).toDouble()
            var g = ubyte(out[i + 1]).toDouble()
            var b = ubyte(out[i + 2]).toDouble()

            val gray = 0.299 * r + 0.587 * g + 0.114 * b
            r = gray + (r - gray) * satBoost
            g = gray + (g - gray) * satBoost
            b = gray + (b - gray) * satBoost

            r *= brightBoost
            g *= brightBoost
            b *= brightBoost

            if (styleId == "anime") {
                r = r * 1.04 + 6.0
                b = b * 0.96 + 4.0
            }

            out[i] = clampByte(jsRound(r))
            out[i + 1] = clampByte(jsRound(g))
            out[i + 2] = clampByte(jsRound(b))
            i += 4
        }
        return out
    }
}

