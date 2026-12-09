package com.cartoonify.core

internal fun jsRound(x: Double): Int = kotlin.math.floor(x + 0.5).toInt()

internal fun clampByte(v: Int): Byte = v.coerceIn(0, 255).toByte()

internal fun ubyte(b: Byte): Int = b.toInt() and 0xFF

