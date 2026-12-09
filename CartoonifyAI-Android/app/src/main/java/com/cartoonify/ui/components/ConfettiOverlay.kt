package com.cartoonify.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin
import kotlin.random.Random

private data class ConfettiParticle(
    val vx: Float,
    val vy: Float,
    val size: Float,
    val color: Color
)

@Composable
fun ConfettiOverlay(triggerKey: Int) {
    if (triggerKey <= 0) return

    var elapsedSec by remember(triggerKey) { mutableFloatStateOf(0f) }
    val particles = remember(triggerKey) {
        val rng = Random(triggerKey)
        val palette = listOf(
            Color(0xFF00F2FE),
            Color(0xFFFF007F),
            Color(0xFFFFB703),
            Color(0xFF06D6A0),
            Color(0xFF7928CA),
            Color(0xFFFFFFFF)
        )
        List(80) {
            // 70-degree spread upward from y = 60%
            val angleDeg = -90.0 + (rng.nextDouble() - 0.5) * 70.0
            val rad = angleDeg * PI / 180.0
            val speed = 420f + rng.nextFloat() * 580f
            ConfettiParticle(
                vx = (cos(rad) * speed).toFloat(),
                vy = (sin(rad) * speed).toFloat(),
                size = 8f + rng.nextFloat() * 10f,
                color = palette[rng.nextInt(palette.size)]
            )
        }
    }

    LaunchedEffect(triggerKey) {
        val startNs = withFrameNanos { it }
        while (true) {
            val nowNs = withFrameNanos { it }
            val sec = (nowNs - startNs) / 1_000_000_000f
            elapsedSec = sec
            if (sec > 1.8f) break
        }
    }

    if (elapsedSec > 1.8f) return

    Canvas(modifier = Modifier.fillMaxSize()) {
        val originX = size.width * 0.5f
        val originY = size.height * 0.6f
        val gravity = 980f
        val alpha = (1f - (elapsedSec / 1.8f)).coerceIn(0f, 1f)

        particles.forEach { p ->
            val x = originX + p.vx * elapsedSec
            val y = originY + p.vy * elapsedSec + 0.5f * gravity * elapsedSec * elapsedSec
            drawRect(
                color = p.color.copy(alpha = alpha),
                topLeft = Offset(x, y),
                size = Size(p.size, p.size * 0.65f)
            )
        }
    }
}

