package com.cartoonify.draw

import android.graphics.Bitmap
import android.graphics.BlurMaskFilter
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.pow
import kotlin.math.roundToInt
import kotlin.math.sin

data class BackgroundTemplate(
    val id: String,
    val name: String,
    val category: String,
    val previewColors: List<Long>,
    val description: String
)

object BackgroundTemplates {
    val ALL: List<BackgroundTemplate> = listOf(
        BackgroundTemplate(
            id = "none",
            name = "Original AI Background",
            category = "Clean",
            previewColors = listOf(0xFF1E2230),
            description = "Keep the original neural-transferred background without template overlay."
        ),
        BackgroundTemplate(
            id = "manga_speed",
            name = "Manga Speed Lines",
            category = "Manga",
            previewColors = listOf(0xFF0A0A0A),
            description = "Dynamic radial black-and-white shonen action focus lines."
        ),
        BackgroundTemplate(
            id = "tokyo_sunset",
            name = "Tokyo Sunset Sky",
            category = "Anime",
            previewColors = listOf(0xFFFA709A, 0xFFFEE140),
            description = "Makoto Shinkai style twilight sky with luminous pink-orange clouds."
        ),
        BackgroundTemplate(
            id = "pop_starburst",
            name = "Pop-Art Starburst",
            category = "Comics",
            previewColors = listOf(0xFFF83600, 0xFFFE8C00),
            description = "Classic American comic book retro radial burst with yellow & orange rays."
        ),
        BackgroundTemplate(
            id = "graffiti_mural",
            name = "Urban Street Graffiti",
            category = "Street Art",
            previewColors = listOf(0xFF0575E6, 0xFF00F260),
            description = "Textured brick wall with neon splatter and spray paint stencil glow."
        ),
        BackgroundTemplate(
            id = "riviera_palms",
            name = "GTA Riviera Palms",
            category = "Game Poster",
            previewColors = listOf(0xFF8A2387, 0xFFE94057, 0xFFF27121),
            description = "Miami Vice & Riviera Rush aesthetic with palm silhouettes & sunset haze."
        ),
        BackgroundTemplate(
            id = "comic_halftone",
            name = "Retro Comic Dots",
            category = "Comics",
            previewColors = listOf(0xFFF7F4EA),
            description = "Vintage pulp print Ben-Day halftone dot pattern with aged paper tone."
        ),
        BackgroundTemplate(
            id = "cyber_grid",
            name = "Cyberpunk Neon Grid",
            category = "Sci-Fi",
            previewColors = listOf(0xFF09090E, 0xFF2B1055),
            description = "Futuristic synthwave laser perspective floor grid with glowing horizon."
        )
    )
}

object BackgroundRenderer {

    fun compositeWithBackground(foreground: Bitmap, templateId: String): Bitmap {
        if (templateId.isBlank() || templateId == "none") {
            return foreground
        }
        val width = foreground.width
        val height = foreground.height

        val composite = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val ctx = Canvas(composite)

        renderTemplateBackground(ctx, templateId, width, height)

        val maskedFg = createCutoutPortrait(foreground, width, height)

        // Drop shadow for cartoon sticker / cel-shaded depth
        val blurRadius = max(1f, (width * 0.04f).roundToInt().toFloat())
        val shadowOffsetY = (height * 0.015f).roundToInt().toFloat()
        val shadowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb((0.45f * 255).roundToInt(), 0, 0, 0)
            maskFilter = BlurMaskFilter(blurRadius * 0.5f, BlurMaskFilter.Blur.NORMAL)
        }
        val alphaBmp = maskedFg.extractAlpha()
        ctx.drawBitmap(alphaBmp, 0f, shadowOffsetY, shadowPaint)
        alphaBmp.recycle()

        // Crisp foreground on top
        ctx.drawBitmap(maskedFg, 0f, 0f, Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG))
        maskedFg.recycle()

        return composite
    }

    fun createCutoutPortrait(source: Bitmap, width: Int, height: Int): Bitmap {
        val maskBitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val maskCtx = Canvas(maskBitmap)

        val cx = width * 0.5f
        val cy = height * 0.48f
        val rx = width * 0.48f
        val ry = height * 0.52f

        val grad = RadialGradient(
            cx, cy, max(1f, rx),
            intArrayOf(
                Color.argb(255, 255, 255, 255),
                Color.argb((0.95f * 255).roundToInt(), 255, 255, 255),
                Color.argb((0.45f * 255).roundToInt(), 255, 255, 255),
                Color.argb(0, 255, 255, 255)
            ),
            floatArrayOf(0.0f, 0.75f, 0.92f, 1.0f),
            Shader.TileMode.CLAMP
        )
        val maskPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = grad
            style = Paint.Style.FILL
        }
        maskCtx.drawOval(RectF(cx - rx, cy - ry, cx + rx, cy + ry), maskPaint)

        // Solid mask for lower torso area
        val solidPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            style = Paint.Style.FILL
        }
        maskCtx.drawRect(width * 0.1f, height * 0.65f, width * 0.9f, height.toFloat(), solidPaint)

        val result = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val resCtx = Canvas(result)
        resCtx.drawBitmap(source, 0f, 0f, null)

        val dstInPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            xfermode = PorterDuffXfermode(PorterDuff.Mode.DST_IN)
        }
        resCtx.drawBitmap(maskBitmap, 0f, 0f, dstInPaint)
        maskBitmap.recycle()

        return result
    }

    fun renderTemplateBackground(ctx: Canvas, templateId: String, width: Int, height: Int) {
        when (templateId) {
            "manga_speed" -> renderMangaSpeedLines(ctx, width, height)
            "tokyo_sunset" -> renderTokyoSunset(ctx, width, height)
            "pop_starburst" -> renderPopStarburst(ctx, width, height)
            "graffiti_mural" -> renderGraffitiMural(ctx, width, height)
            "riviera_palms" -> renderRivieraPalms(ctx, width, height)
            "comic_halftone" -> renderComicHalftone(ctx, width, height)
            "cyber_grid" -> renderCyberGrid(ctx, width, height)
            else -> {
                val p = Paint().apply { color = Color.parseColor("#12141e") }
                ctx.drawRect(0f, 0f, width.toFloat(), height.toFloat(), p)
            }
        }
    }

    fun renderMangaSpeedLines(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()
        val bgPaint = Paint().apply { color = Color.WHITE; style = Paint.Style.FILL }
        ctx.drawRect(0f, 0f, w, h, bgPaint)

        val cx = w * 0.5f
        val cy = h * 0.42f
        val maxR = hypot(w.toDouble(), h.toDouble()).toFloat()
        val innerR = w * 0.22f
        val rayCount = 80

        val rayPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#0a0c14")
            style = Paint.Style.FILL
        }

        for (i in 0 until rayCount) {
            val angle = (i.toDouble() / rayCount) * PI * 2.0
            val angleW = (PI * 2.0 / rayCount) * (0.35 + (i % 3) * 0.15)

            val x1 = cx + (cos(angle - angleW) * maxR).toFloat()
            val y1 = cy + (sin(angle - angleW) * maxR).toFloat()
            val x2 = cx + (cos(angle + angleW) * maxR).toFloat()
            val y2 = cy + (sin(angle + angleW) * maxR).toFloat()

            val rOffset = innerR * (0.85f + (i % 4) * 0.15f)
            val inX = cx + (cos(angle) * rOffset).toFloat()
            val inY = cy + (sin(angle) * rOffset).toFloat()

            val path = Path().apply {
                moveTo(inX, inY)
                lineTo(x1, y1)
                lineTo(x2, y2)
                close()
            }
            ctx.drawPath(path, rayPaint)
        }
    }

    fun renderTokyoSunset(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()

        val skyPaint = Paint().apply {
            shader = LinearGradient(
                0f, 0f, 0f, h,
                intArrayOf(
                    Color.parseColor("#1c1b3d"),
                    Color.parseColor("#49235e"),
                    Color.parseColor("#b83b5e"),
                    Color.parseColor("#f08a5d"),
                    Color.parseColor("#fee140")
                ),
                floatArrayOf(0.0f, 0.35f, 0.65f, 0.85f, 1.0f),
                Shader.TileMode.CLAMP
            )
        }
        ctx.drawRect(0f, 0f, w, h, skyPaint)

        val sunPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                w * 0.5f, h * 0.65f, max(1f, w * 0.45f),
                intArrayOf(
                    Color.argb((0.7f * 255).roundToInt(), 255, 255, 220),
                    Color.argb((0.4f * 255).roundToInt(), 255, 170, 70),
                    Color.argb(0, 255, 120, 50)
                ),
                floatArrayOf(0.0f, 0.4f, 1.0f),
                Shader.TileMode.CLAMP
            )
        }
        ctx.drawRect(0f, 0f, w, h, sunPaint)

        val bldgPaint = Paint().apply {
            color = Color.argb((0.75f * 255).roundToInt(), 24, 16, 45)
            style = Paint.Style.FILL
        }
        val bldgWidth = w / 18f
        for (i in 0 until 20) {
            val bH = (0.15 + sin(i * 3.7) * 0.1 + (i % 3) * 0.05).toFloat() * h
            val left = i * bldgWidth - 10f
            val top = h * 0.85f - bH
            ctx.drawRect(left, top, left + bldgWidth + 2f, top + bH + h * 0.2f, bldgPaint)
        }
    }

    fun renderPopStarburst(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()
        val cx = w * 0.5f
        val cy = h * 0.45f

        val bgPaint = Paint().apply {
            shader = RadialGradient(
                cx, cy, max(1f, w * 0.8f),
                intArrayOf(Color.parseColor("#ffd200"), Color.parseColor("#ff6a00")),
                floatArrayOf(0f, 1f),
                Shader.TileMode.CLAMP
            )
        }
        ctx.drawRect(0f, 0f, w, h, bgPaint)

        val maxR = hypot(w.toDouble(), h.toDouble()).toFloat()
        val rays = 28
        val rayPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#ee0979")
            style = Paint.Style.FILL
        }

        var i = 0
        while (i < rays) {
            val a1 = (i.toDouble() / rays) * PI * 2.0
            val a2 = ((i + 1).toDouble() / rays) * PI * 2.0
            val path = Path().apply {
                moveTo(cx, cy)
                lineTo(cx + (cos(a1) * maxR).toFloat(), cy + (sin(a1) * maxR).toFloat())
                lineTo(cx + (cos(a2) * maxR).toFloat(), cy + (sin(a2) * maxR).toFloat())
                close()
            }
            ctx.drawPath(path, rayPaint)
            i += 2
        }
    }

    fun renderGraffitiMural(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()

        ctx.drawRect(0f, 0f, w, h, Paint().apply { color = Color.parseColor("#1c1f2b") })

        val linePaint = Paint().apply {
            color = Color.argb((0.06f * 255).roundToInt(), 255, 255, 255)
            strokeWidth = 1.5f
            style = Paint.Style.STROKE
        }
        val rowH = 18f
        val brickW = 42f

        var y = 0f
        while (y < h) {
            ctx.drawLine(0f, y, w, y, linePaint)
            val offset = (floor((y / rowH).toDouble()).toInt() % 2) * (brickW / 2f)
            var x = offset
            while (x < w) {
                ctx.drawLine(x, y, x, y + rowH, linePaint)
                x += brickW
            }
            y += rowH
        }

        data class Splatter(val x: Float, val y: Float, val r: Float, val color: Int)
        val splatters = listOf(
            Splatter(w * 0.2f, h * 0.25f, w * 0.25f, Color.argb((0.35f * 255).roundToInt(), 0, 242, 254)),
            Splatter(w * 0.8f, h * 0.35f, w * 0.28f, Color.argb((0.35f * 255).roundToInt(), 255, 0, 127)),
            Splatter(w * 0.5f, h * 0.8f, w * 0.32f, Color.argb((0.25f * 255).roundToInt(), 56, 239, 125))
        )

        for (s in splatters) {
            val spPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                shader = RadialGradient(
                    s.x, s.y, max(1f, s.r),
                    intArrayOf(s.color, Color.TRANSPARENT),
                    floatArrayOf(0f, 1f),
                    Shader.TileMode.CLAMP
                )
            }
            ctx.drawRect(0f, 0f, w, h, spPaint)
        }
    }

    fun renderRivieraPalms(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()

        val bgPaint = Paint().apply {
            shader = LinearGradient(
                0f, 0f, 0f, h,
                intArrayOf(
                    Color.parseColor("#3a1c71"),
                    Color.parseColor("#d76d77"),
                    Color.parseColor("#ffaf7b"),
                    Color.parseColor("#f9d423")
                ),
                floatArrayOf(0.0f, 0.4f, 0.75f, 1.0f),
                Shader.TileMode.CLAMP
            )
        }
        ctx.drawRect(0f, 0f, w, h, bgPaint)

        drawPalmTree(ctx, w * 0.08f, h, w * 0.35f, h * 0.65f)
        drawPalmTree(ctx, w * 0.92f, h, -w * 0.35f, h * 0.60f)
    }

    fun drawPalmTree(ctx: Canvas, rootX: Float, rootY: Float, reachX: Float, reachY: Float) {
        val palmColor = Color.argb((0.85f * 255).roundToInt(), 25, 12, 38)
        val trunkPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palmColor
            style = Paint.Style.FILL
        }

        val trunkPath = Path().apply {
            moveTo(rootX - 10f, rootY)
            quadTo(rootX + reachX * 0.4f, rootY - reachY * 0.5f, rootX + reachX, rootY - reachY)
            quadTo(rootX + reachX * 0.4f, rootY - reachY * 0.5f, rootX + 10f, rootY)
            close()
        }
        ctx.drawPath(trunkPath, trunkPaint)

        val topX = rootX + reachX
        val topY = rootY - reachY
        val frondCount = 6
        val frondPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palmColor
            style = Paint.Style.STROKE
            strokeWidth = 6f
        }
        for (i in 0 until frondCount) {
            val angle = (i.toDouble() / frondCount) * PI - PI * 0.2
            val fLen = 90f
            val frondPath = Path().apply {
                moveTo(topX, topY)
                quadTo(
                    topX + (cos(angle) * fLen * 0.8).toFloat(),
                    topY - (sin(angle) * fLen * 0.4).toFloat(),
                    topX + (cos(angle) * fLen).toFloat(),
                    topY - (sin(angle) * fLen).toFloat() + 20f
                )
            }
            ctx.drawPath(frondPath, frondPaint)
        }
    }

    fun renderComicHalftone(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()

        ctx.drawRect(0f, 0f, w, h, Paint().apply { color = Color.parseColor("#f6f0dc") })

        val dotSpacing = 16
        val cx = w * 0.5f
        val cy = h * 0.45f
        val maxD = hypot(w.toDouble(), h.toDouble()).toFloat() * 0.5f

        val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#e63946")
            style = Paint.Style.FILL
        }

        var y = 0
        while (y < height) {
            var x = 0
            while (x < width) {
                val dist = hypot((x - cx).toDouble(), (y - cy).toDouble()).toFloat()
                val radius = max(1f, (1f - dist / maxD) * 5.5f)
                ctx.drawCircle(x.toFloat(), y.toFloat(), radius, dotPaint)
                x += dotSpacing
            }
            y += dotSpacing
        }
    }

    fun renderCyberGrid(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()

        val skyPaint = Paint().apply {
            shader = LinearGradient(
                0f, 0f, 0f, h * 0.65f,
                intArrayOf(Color.parseColor("#0a0618"), Color.parseColor("#2c0b4d")),
                floatArrayOf(0f, 1f),
                Shader.TileMode.CLAMP
            )
        }
        ctx.drawRect(0f, 0f, w, h * 0.65f, skyPaint)

        val sunR = w * 0.22f
        val sunY = h * 0.55f
        val sunPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = LinearGradient(
                0f, sunY - sunR, 0f, sunY + sunR,
                intArrayOf(Color.parseColor("#ff007f"), Color.parseColor("#ffd200")),
                floatArrayOf(0f, 1f),
                Shader.TileMode.CLAMP
            )
        }
        ctx.drawCircle(w * 0.5f, sunY, sunR, sunPaint)

        val floorY = h * 0.62f
        ctx.drawRect(0f, floorY, w, h, Paint().apply { color = Color.parseColor("#06030c") })

        val gridPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#00f2fe")
            strokeWidth = 1.5f
            style = Paint.Style.STROKE
        }

        val vanishX = w * 0.5f
        val vanishY = floorY
        val rayCols = 16
        for (i in -rayCols..rayCols) {
            val bottomX = vanishX + i * (w / 10f)
            ctx.drawLine(vanishX, vanishY, bottomX, h, gridPaint)
        }

        for (i in 1..8) {
            val py = floorY + (i / 8.0).pow(2.2).toFloat() * (h - floorY)
            ctx.drawLine(0f, py, w, py, gridPaint)
        }
    }
}

