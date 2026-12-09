package com.cartoonify.draw

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.pow
import kotlin.math.roundToInt
import kotlin.math.sin

object OverlayRenderer {

    fun applyStyleOverlay(
        source: Bitmap,
        styleId: String,
        overlayPosterBadge: Boolean = true,
        overlayActionBox: Boolean = true
    ): Bitmap {
        val out = if (source.isMutable && source.config == Bitmap.Config.ARGB_8888) {
            source
        } else {
            source.copy(Bitmap.Config.ARGB_8888, true)
        }
        val ctx = Canvas(out)
        val w = out.width
        val h = out.height

        when (styleId) {
            "game_poster" -> if (overlayPosterBadge) drawGamePosterBadges(ctx, w, h)
            "action_figure" -> if (overlayActionBox) drawActionFigureBox(ctx, w, h)
            "street_art" -> drawStreetArtSplatter(ctx, w, h)
            "comic_book" -> drawComicBook(ctx, w, h)
            "cyberpunk" -> drawCyberpunk(ctx, w, h)
            "caricature" -> drawCaricatureBadge(ctx, w, h)
            "pixar3d" -> draw3DPixarBadge(ctx, w, h)
            "anime" -> drawAnimeBadge(ctx, w, h)
            "claymation" -> drawClaymationBadge(ctx, w, h)
            "shinkai" -> drawShinkai(ctx, w, h)
        }
        return out
    }

    private fun drawTextMiddle(ctx: Canvas, text: String, x: Float, centerY: Float, paint: Paint) {
        val fm = paint.fontMetrics
        val drawY = centerY - (fm.ascent + fm.descent) / 2f
        ctx.drawText(text, x, drawY, paint)
    }

    private fun makeTypeface(family: Typeface = Typeface.SANS_SERIF, bold: Boolean = true, italic: Boolean = false): Typeface {
        val style = when {
            bold && italic -> Typeface.BOLD_ITALIC
            bold -> Typeface.BOLD
            italic -> Typeface.ITALIC
            else -> Typeface.NORMAL
        }
        return Typeface.create(family, style)
    }

    fun drawGamePosterBadges(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()
        val bannerY = h * 0.12f

        val titlePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            textAlign = Paint.Align.CENTER
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (w * 0.09f).roundToInt().toFloat()
        }

        // Drop shadow
        val shadowPaint = Paint(titlePaint).apply {
            color = Color.BLACK
            style = Paint.Style.FILL
        }
        drawTextMiddle(ctx, "RIVIERA", w * 0.5f + 4f, bannerY - 14f + 4f, shadowPaint)
        titlePaint.textSize = (w * 0.08f).roundToInt().toFloat()
        shadowPaint.textSize = titlePaint.textSize
        drawTextMiddle(ctx, "RUSH", w * 0.5f + 4f, bannerY + 28f + 4f, shadowPaint)

        // Gradient text + stroke
        val grad = LinearGradient(
            0f, bannerY - 30f, 0f, bannerY + 40f,
            intArrayOf(Color.WHITE, Color.parseColor("#FFE600"), Color.parseColor("#FF3B30")),
            floatArrayOf(0f, 0.5f, 1f),
            Shader.TileMode.CLAMP
        )
        val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            textAlign = Paint.Align.CENTER
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            style = Paint.Style.STROKE
            strokeWidth = 6f
            strokeJoin = Paint.Join.ROUND
            color = Color.BLACK
        }
        val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            textAlign = Paint.Align.CENTER
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            style = Paint.Style.FILL
            shader = grad
        }

        val rivieraSize = (w * 0.09f).roundToInt().toFloat()
        strokePaint.textSize = rivieraSize
        fillPaint.textSize = rivieraSize
        drawTextMiddle(ctx, "RIVIERA", w * 0.5f, bannerY - 14f, strokePaint)
        drawTextMiddle(ctx, "RIVIERA", w * 0.5f, bannerY - 14f, fillPaint)

        val rushSize = (w * 0.08f).roundToInt().toFloat()
        strokePaint.textSize = rushSize
        fillPaint.textSize = rushSize
        drawTextMiddle(ctx, "RUSH", w * 0.5f, bannerY + 28f, strokePaint)
        drawTextMiddle(ctx, "RUSH", w * 0.5f, bannerY + 28f, fillPaint)

        // Next-Gen PS5 Badge top-left
        val psW = (w * 0.22f).roundToInt().toFloat()
        val psH = (h * 0.038f).roundToInt().toFloat()
        val psX = w * 0.04f
        val psY = h * 0.03f
        ctx.drawRect(psX, psY, psX + psW, psY + psH, Paint().apply { color = Color.parseColor("#003791") })

        val psTextPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (psH * 0.55f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "PS5 • 4K 60FPS", psX + psW / 2f, psY + psH * 0.55f, psTextPaint)

        // ESRB / Game Rating Badge bottom left
        val badgeSize = (w * 0.09f).roundToInt().toFloat()
        val badgeX = w * 0.06f
        val badgeY = h * 0.88f
        val badgeH = badgeSize * 1.2f
        ctx.drawRect(badgeX, badgeY, badgeX + badgeSize, badgeY + badgeH, Paint().apply { color = Color.WHITE })
        ctx.drawRect(
            badgeX, badgeY, badgeX + badgeSize, badgeY + badgeH,
            Paint().apply {
                color = Color.BLACK
                style = Paint.Style.STROKE
                strokeWidth = 3f
            }
        )
        val mPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.BLACK
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (badgeSize * 0.65f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "M", badgeX + badgeSize * 0.5f, badgeY + badgeSize * 0.6f, mPaint)
    }

    fun drawActionFigureBox(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()
        val margin = (w * 0.04f).roundToInt().toFloat()

        // Outer blister card border
        ctx.drawRect(
            margin, margin, w - margin, h - margin,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.parseColor("#FFCC00")
                style = Paint.Style.STROKE
                strokeWidth = 8f
            }
        )

        // Vintage Branding Card Header
        val headerH = h * 0.14f
        ctx.drawRect(
            margin, margin, w - margin, margin + headerH,
            Paint().apply { color = Color.parseColor("#E63946") }
        )

        // Top hanger slot
        val slotW = w * 0.22f
        val slotH = 14f
        val slotX = (w - slotW) / 2f
        val slotY = margin + 12f
        ctx.drawRoundRect(
            RectF(slotX, slotY, slotX + slotW, slotY + slotH),
            7f, 7f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#111111") }
        )

        val titlePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (w * 0.075f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "ACTION FIGURE", w / 2f, margin + h * 0.07f, titlePaint)

        val subPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FFD166")
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (w * 0.035f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "LIMITED COLLECTOR EDITION • 100% ARTICULATED", w / 2f, margin + h * 0.11f, subPaint)

        // Plastic Bubble Highlight Glare
        val glarePaint = Paint().apply {
            shader = LinearGradient(
                0f, h * 0.2f, w, h * 0.8f,
                intArrayOf(
                    Color.argb((0.28f * 255).roundToInt(), 255, 255, 255),
                    Color.argb((0.06f * 255).roundToInt(), 255, 255, 255),
                    Color.argb(0, 255, 255, 255),
                    Color.argb((0.15f * 255).roundToInt(), 255, 255, 255)
                ),
                floatArrayOf(0f, 0.15f, 0.5f, 0.85f),
                Shader.TileMode.CLAMP
            )
        }
        ctx.drawRect(margin + 6f, margin + headerH, w - margin - 6f, margin + headerH + h * 0.72f, glarePaint)

        // Bottom Name Plate
        val plateH = h * 0.09f
        ctx.drawRect(
            margin, h - margin - plateH, w - margin, h - margin,
            Paint().apply { color = Color.parseColor("#1D3557") }
        )

        val platePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#F1FAEE")
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (w * 0.05f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "THE CARTOON HERO // VINTAGE SERIES", w / 2f, h - margin - h * 0.045f, platePaint)
    }

    fun drawStreetArtSplatter(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()
        val colors = intArrayOf(
            Color.parseColor("#00F2FE"),
            Color.parseColor("#4FACFE"),
            Color.parseColor("#FF007F"),
            Color.parseColor("#FFE600"),
            Color.parseColor("#38EF7D")
        )

        data class Splatter(val x: Float, val y: Float, val r: Float, val c: Int)
        val splatters = listOf(
            Splatter(w * 0.12f, h * 0.15f, 14f, 0),
            Splatter(w * 0.88f, h * 0.18f, 18f, 2),
            Splatter(w * 0.10f, h * 0.84f, 16f, 3),
            Splatter(w * 0.90f, h * 0.82f, 20f, 1),
            Splatter(w * 0.25f, h * 0.08f, 10f, 4),
            Splatter(w * 0.78f, h * 0.90f, 12f, 2)
        )

        val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
        for (s in splatters) {
            dotPaint.color = colors[s.c]
            ctx.drawCircle(s.x, s.y, s.r, dotPaint)
            ctx.drawCircle(s.x, s.y + s.r * 1.6f, s.r * 0.45f, dotPaint)
            ctx.drawCircle(s.x + 1f, s.y + s.r * 2.6f, s.r * 0.28f, dotPaint)
        }

        // Stencil graffiti badge in bottom-right
        val tagW = (w * 0.44f).roundToInt().toFloat()
        val tagH = (h * 0.055f).roundToInt().toFloat()
        val tagX = w - tagW - w * 0.05f
        val tagY = h - tagH - h * 0.05f

        ctx.save()
        ctx.translate(tagX + tagW / 2f, tagY + tagH / 2f)
        ctx.rotate((-0.06 * 180.0 / PI).toFloat())

        ctx.drawRect(
            -tagW / 2f, -tagH / 2f, tagW / 2f, tagH / 2f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.argb((0.75f * 255).roundToInt(), 0, 0, 0) }
        )
        ctx.drawRect(
            -tagW / 2f, -tagH / 2f, tagW / 2f, tagH / 2f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.parseColor("#00F2FE")
                style = Paint.Style.STROKE
                strokeWidth = 2f
            }
        )
        val tagPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FFE600")
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (tagH * 0.52f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "★ STREET ART AI ★", 0f, 1f, tagPaint)
        ctx.restore()
    }

    fun drawComicBook(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()

        // Ben-Day Halftone screen dot pattern overlay
        val dotStep = 18
        val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb((0.09f * 255).roundToInt(), 255, 230, 0)
            style = Paint.Style.FILL
        }
        var y = 10
        while (y < height) {
            var x = 10
            while (x < width) {
                ctx.drawCircle(x.toFloat(), y.toFloat(), 3f, dotPaint)
                x += dotStep
            }
            y += dotStep
        }

        // Heavy Black Comic Book Frame
        ctx.drawRect(
            7f, 7f, w - 7f, h - 7f,
            Paint().apply {
                color = Color.parseColor("#111111")
                style = Paint.Style.STROKE
                strokeWidth = 14f
            }
        )
        // Inner White Line
        ctx.drawRect(
            15f, 15f, w - 15f, h - 15f,
            Paint().apply {
                color = Color.WHITE
                style = Paint.Style.STROKE
                strokeWidth = 2f
            }
        )

        // 1. Narration Box in top-left: "MEANWHILE..."
        val boxW = (w * 0.36f).roundToInt().toFloat()
        val boxH = (h * 0.048f).roundToInt().toFloat()
        ctx.drawRect(20f, 20f, 20f + boxW, 20f + boxH, Paint().apply { color = Color.parseColor("#FFE600") })
        ctx.drawRect(
            20f, 20f, 20f + boxW, 20f + boxH,
            Paint().apply {
                color = Color.BLACK
                style = Paint.Style.STROKE
                strokeWidth = 3f
            }
        )
        val narrPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.BLACK
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (boxH * 0.48f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "MEANWHILE...", 20f + boxW / 2f, 20f + boxH / 2f, narrPaint)

        // 2. Action Starburst in top-right: "POW!"
        val burstCX = w - w * 0.16f
        val burstCY = h * 0.14f
        val outerR = (w * 0.13f).roundToInt().toFloat()
        val innerR = (w * 0.075f).roundToInt().toFloat()
        val spikes = 14

        ctx.save()
        ctx.translate(burstCX, burstCY)
        ctx.rotate((-0.1 * 180.0 / PI).toFloat())

        val outerPath = Path()
        for (i in 0 until spikes * 2) {
            val r = if (i % 2 == 0) outerR else innerR
            val angle = (i * PI) / spikes
            val px = (cos(angle) * r).toFloat()
            val py = (sin(angle) * r).toFloat()
            if (i == 0) outerPath.moveTo(px, py) else outerPath.lineTo(px, py)
        }
        outerPath.close()
        ctx.drawPath(outerPath, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#FF3B30"); style = Paint.Style.FILL })
        ctx.drawPath(
            outerPath,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.BLACK
                style = Paint.Style.STROKE
                strokeWidth = 4f
            }
        )

        val innerPath = Path()
        for (i in 0 until spikes * 2) {
            val r = (if (i % 2 == 0) outerR else innerR) * 0.78f
            val angle = (i * PI) / spikes
            val px = (cos(angle) * r).toFloat()
            val py = (sin(angle) * r).toFloat()
            if (i == 0) innerPath.moveTo(px, py) else innerPath.lineTo(px, py)
        }
        innerPath.close()
        ctx.drawPath(innerPath, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#FFE600"); style = Paint.Style.FILL })

        val powSize = (outerR * 0.65f).roundToInt().toFloat()
        val powStroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.BLACK
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = powSize
            textAlign = Paint.Align.CENTER
            style = Paint.Style.STROKE
            strokeWidth = 4f
            strokeJoin = Paint.Join.ROUND
        }
        val powFill = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FF3B30")
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = powSize
            textAlign = Paint.Align.CENTER
            style = Paint.Style.FILL
        }
        drawTextMiddle(ctx, "POW!", 0f, 0f, powStroke)
        drawTextMiddle(ctx, "POW!", 0f, 0f, powFill)
        ctx.restore()
    }

    fun drawCyberpunk(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()

        val horizonY = h * 0.72f
        val gridPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 1.5f
            shader = LinearGradient(
                0f, horizonY, 0f, h,
                Color.argb((0.25f * 255).roundToInt(), 255, 0, 127),
                Color.argb((0.45f * 255).roundToInt(), 0, 242, 254),
                Shader.TileMode.CLAMP
            )
        }

        val numHLines = 8
        for (i in 1..numHLines) {
            val progress = (i.toDouble() / numHLines).pow(1.8).toFloat()
            val py = horizonY + progress * (h - horizonY)
            ctx.drawLine(0f, py, w, py, gridPaint)
        }

        val centerX = w * 0.5f
        val numVLines = 12
        for (i in -numVLines..numVLines) {
            val bottomX = centerX + (i * w) / (numVLines * 0.75f)
            ctx.drawLine(centerX, horizonY, bottomX, h, gridPaint)
        }

        // Horizon neon line
        val neonPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#00F2FE")
            style = Paint.Style.STROKE
            strokeWidth = 3f
            setShadowLayer(12f, 0f, 0f, Color.parseColor("#00F2FE"))
        }
        ctx.drawLine(0f, horizonY, w, horizonY, neonPaint)

        // HUD crosshair reticle top-right
        val retX = w * 0.88f
        val retY = h * 0.12f
        val retR = (w * 0.055f).roundToInt().toFloat()
        val retPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#00F2FE")
            style = Paint.Style.STROKE
            strokeWidth = 2f
            setShadowLayer(8f, 0f, 0f, Color.parseColor("#00F2FE"))
        }
        ctx.drawCircle(retX, retY, retR, retPaint)
        ctx.drawLine(retX - retR * 1.4f, retY, retX + retR * 1.4f, retY, retPaint)
        ctx.drawLine(retX, retY - retR * 1.4f, retX, retY + retR * 1.4f, retPaint)

        // Top-left HUD telemetry banner
        val hudLeft = w * 0.05f
        val hudTop = h * 0.04f
        val hudW = w * 0.50f
        val hudH = h * 0.04f
        ctx.drawRect(
            hudLeft, hudTop, hudLeft + hudW, hudTop + hudH,
            Paint().apply { color = Color.argb((0.75f * 255).roundToInt(), 10, 12, 24) }
        )
        ctx.drawRect(
            hudLeft, hudTop, hudLeft + hudW, hudTop + hudH,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.parseColor("#FF007F")
                style = Paint.Style.STROKE
                strokeWidth = 1.5f
            }
        )
        val hudTextPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#00F2FE")
            typeface = makeTypeface(Typeface.MONOSPACE, bold = true)
            textSize = (h * 0.022f).roundToInt().toFloat()
            textAlign = Paint.Align.LEFT
        }
        drawTextMiddle(ctx, "SYS.NEON // OVERDRIVE 2099", w * 0.07f, hudTop + hudH * 0.52f, hudTextPaint)
    }

    fun drawCaricatureBadge(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()
        val sealR = (w * 0.09f).roundToInt().toFloat()
        val sealX = w * 0.13f
        val sealY = h * 0.88f

        ctx.save()
        ctx.translate(sealX, sealY)
        ctx.drawCircle(0f, 0f, sealR, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#FFCC00") })
        ctx.drawCircle(
            0f, 0f, sealR,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.parseColor("#B8860B")
                style = Paint.Style.STROKE
                strokeWidth = 4f
            }
        )
        ctx.drawCircle(
            0f, 0f, sealR * 0.84f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.parseColor("#7A5800")
                style = Paint.Style.STROKE
                strokeWidth = 2f
            }
        )

        val emojiPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#222222")
            textSize = (sealR * 0.65f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "😆", 0f, -sealR * 0.12f, emojiPaint)

        val labelPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#7A5800")
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (sealR * 0.28f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "BIG HEAD", 0f, sealR * 0.48f, labelPaint)
        ctx.restore()

        val sigPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb((0.7f * 255).roundToInt(), 255, 255, 255)
            typeface = makeTypeface(Typeface.SERIF, bold = true, italic = true)
            textSize = (w * 0.035f).roundToInt().toFloat()
            textAlign = Paint.Align.RIGHT
        }
        ctx.drawText("- Caricature Studio AI -", w * 0.94f, h * 0.96f, sigPaint)
    }

    fun draw3DPixarBadge(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()
        val pillW = (w * 0.48f).roundToInt().toFloat()
        val pillH = (h * 0.048f).roundToInt().toFloat()
        val pillX = w - pillW - w * 0.04f
        val pillY = h * 0.03f

        val rect = RectF(pillX, pillY, pillX + pillW, pillY + pillH)
        ctx.drawRoundRect(
            rect, pillH / 2f, pillH / 2f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.argb((0.75f * 255).roundToInt(), 20, 24, 40) }
        )
        ctx.drawRoundRect(
            rect, pillH / 2f, pillH / 2f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.argb((0.8f * 255).roundToInt(), 146, 239, 253)
                style = Paint.Style.STROKE
                strokeWidth = 2f
                setShadowLayer(10f, 0f, 0f, Color.parseColor("#4E65FF"))
            }
        )
        val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#92EFFD")
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (pillH * 0.48f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "✨ DISNEY 3D AVATAR", pillX + pillW / 2f, pillY + pillH / 2f, textPaint)
    }

    fun drawAnimeBadge(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()
        val pillW = (w * 0.44f).roundToInt().toFloat()
        val pillH = (h * 0.048f).roundToInt().toFloat()
        val pillX = w * 0.04f
        val pillY = h * 0.03f

        val rect = RectF(pillX, pillY, pillX + pillW, pillY + pillH)
        ctx.drawRoundRect(
            rect, pillH / 2f, pillH / 2f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.argb((0.75f * 255).roundToInt(), 28, 12, 35) }
        )
        ctx.drawRoundRect(
            rect, pillH / 2f, pillH / 2f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.argb((0.8f * 255).roundToInt(), 255, 107, 139)
                style = Paint.Style.STROKE
                strokeWidth = 2f
                setShadowLayer(10f, 0f, 0f, Color.parseColor("#FF6B8B"))
            }
        )
        val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FFB3C6")
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (pillH * 0.48f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "🌸 ANIME AI • 日本", pillX + pillW / 2f, pillY + pillH / 2f, textPaint)

        fun drawSparkle(x: Float, y: Float, r: Float) {
            ctx.drawCircle(x, y, r * 0.3f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE })
            val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.parseColor("#FFE600")
                strokeWidth = 1.5f
                style = Paint.Style.STROKE
            }
            ctx.drawLine(x - r, y, x + r, y, p)
            ctx.drawLine(x, y - r, x, y + r, p)
        }
        drawSparkle(w * 0.90f, h * 0.12f, 10f)
        drawSparkle(w * 0.85f, h * 0.20f, 6f)
        drawSparkle(w * 0.12f, h * 0.80f, 8f)
    }

    fun drawClaymationBadge(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()
        val pillW = (w * 0.44f).roundToInt().toFloat()
        val pillH = (h * 0.048f).roundToInt().toFloat()
        val pillX = w - pillW - w * 0.04f
        val pillY = h * 0.03f

        val rect = RectF(pillX, pillY, pillX + pillW, pillY + pillH)
        ctx.drawRoundRect(
            rect, pillH / 2f, pillH / 2f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.argb((0.75f * 255).roundToInt(), 60, 25, 25) }
        )
        ctx.drawRoundRect(
            rect, pillH / 2f, pillH / 2f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.parseColor("#FF5858")
                style = Paint.Style.STROKE
                strokeWidth = 2f
            }
        )
        val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FFD166")
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (pillH * 0.48f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "🧸 CLAYMATION 3D", pillX + pillW / 2f, pillY + pillH / 2f, textPaint)
    }

    fun drawShinkai(ctx: Canvas, width: Int, height: Int) {
        val w = width.toFloat()
        val h = height.toFloat()
        val barH = (h * 0.045f).roundToInt().toFloat()

        val barPaint = Paint().apply { color = Color.BLACK }
        ctx.drawRect(0f, 0f, w, barH, barPaint)
        ctx.drawRect(0f, h - barH, w, h, barPaint)

        val pillW = (w * 0.44f).roundToInt().toFloat()
        val pillH = (h * 0.042f).roundToInt().toFloat()
        val pillX = w * 0.04f
        val pillY = barH + 6f
        val rect = RectF(pillX, pillY, pillX + pillW, pillY + pillH)

        ctx.drawRoundRect(
            rect, pillH / 2f, pillH / 2f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.argb((0.8f * 255).roundToInt(), 10, 20, 35) }
        )
        ctx.drawRoundRect(
            rect, pillH / 2f, pillH / 2f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.parseColor("#4FACFE")
                style = Paint.Style.STROKE
                strokeWidth = 1.5f
            }
        )
        val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#A0E9FF")
            typeface = makeTypeface(Typeface.SANS_SERIF, bold = true)
            textSize = (pillH * 0.48f).roundToInt().toFloat()
            textAlign = Paint.Align.CENTER
        }
        drawTextMiddle(ctx, "🎬 SHINKAI CINEMA AI", pillX + pillW / 2f, pillY + pillH / 2f, textPaint)

        val flareY = h * 0.35f
        val flarePaint = Paint().apply {
            shader = LinearGradient(
                0f, flareY, w, flareY,
                intArrayOf(
                    Color.argb(0, 0, 242, 254),
                    Color.argb((0.1f * 255).roundToInt(), 0, 242, 254),
                    Color.argb((0.35f * 255).roundToInt(), 255, 255, 255),
                    Color.argb((0.1f * 255).roundToInt(), 79, 172, 254),
                    Color.argb(0, 0, 242, 254)
                ),
                floatArrayOf(0f, 0.3f, 0.5f, 0.7f, 1f),
                Shader.TileMode.CLAMP
            )
        }
        ctx.drawRect(0f, flareY - 2f, w, flareY + 2f, flarePaint)
    }
}

