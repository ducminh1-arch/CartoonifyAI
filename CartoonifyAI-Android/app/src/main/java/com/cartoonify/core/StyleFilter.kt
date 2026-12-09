package com.cartoonify.core

object StyleFilter {
    fun applyClassicFilters(
        src: ByteArray,
        width: Int,
        height: Int,
        styleId: String,
        lineStrength: Double,
        saturation: Double,
        brightness: Double
    ): ByteArray {
        val buf1 = ByteArray(width * height * 4)
        val buf2 = ByteArray(width * height * 4)

        Kuwahara.applyKuwaharaFilter(src, buf1, width, height, 3)
        Kuwahara.applyKuwaharaFilter(buf1, buf2, width, height, 2)

        val edgeMask = InkEdges.computeInkEdges(buf2, width, height, lineStrength, styleId)
        ColorGrading.applyStyleColorGrading(buf2, width, height, styleId, saturation, brightness, edgeMask)
        return buf2
    }
}

