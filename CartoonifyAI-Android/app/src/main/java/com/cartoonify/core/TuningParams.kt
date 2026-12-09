package com.cartoonify.core

data class TuningParams(
    val warpFactor: Float = 0.2f,
    val chinTaper: Float = 0.2f,
    val eyeMagnify: Float = 0.2f,
    val lineStrength: Float = 0.75f,
    val saturation: Float = 1.35f,
    val brightness: Float = 1.05f,
    val enableFaceAlign: Boolean = true,
    val showLandmarks: Boolean = false,
    val overlayPosterBadge: Boolean = true,
    val overlayActionBox: Boolean = true
) {
    fun withStyle(style: CartoonStyle): TuningParams {
        val p = style.params
        return copy(
            lineStrength = p.lineStrength,
            saturation = p.saturation,
            brightness = p.brightness,
            warpFactor = p.warpFactor,
            eyeMagnify = p.eyeMagnify,
            chinTaper = p.chinTaper ?: chinTaper
        )
    }
}

