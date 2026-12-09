package com.cartoonify.inference

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.net.Uri
import androidx.exifinterface.media.ExifInterface
import java.io.InputStream
import kotlin.math.max
import kotlin.math.roundToInt

object ImageUtils {

    fun decodeUriWithExif(context: Context, uri: Uri): Bitmap {
        val orientation = context.contentResolver.openInputStream(uri)?.use { stream ->
            ExifInterface(stream).getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL
            )
        } ?: ExifInterface.ORIENTATION_NORMAL

        val rawBitmap = context.contentResolver.openInputStream(uri)?.use { stream ->
            decodeSampledBitmap(stream)
        } ?: throw IllegalArgumentException("Cannot open image URI: $uri")

        return applyExifOrientation(rawBitmap, orientation)
    }

    fun decodeAssetBitmap(context: Context, assetPath: String): Bitmap {
        return context.assets.open(assetPath).use { stream ->
            BitmapFactory.decodeStream(stream)
                ?: throw IllegalArgumentException("Cannot decode asset: $assetPath")
        }.ensureArgb8888()
    }

    private fun decodeSampledBitmap(stream: InputStream): Bitmap {
        val bytes = stream.readBytes()
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)

        var sampleSize = 1
        val maxSide = max(bounds.outWidth, bounds.outHeight)
        while (maxSide / sampleSize > 2048) {
            sampleSize *= 2
        }

        val options = BitmapFactory.Options().apply {
            inSampleSize = sampleSize
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }
        return BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)?.ensureArgb8888()
            ?: throw IllegalArgumentException("Failed to decode bitmap")
    }

    fun applyExifOrientation(bitmap: Bitmap, orientation: Int): Bitmap {
        val matrix = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(270f)
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.preScale(-1f, 1f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.preScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                matrix.postRotate(90f)
                matrix.preScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                matrix.postRotate(270f)
                matrix.preScale(-1f, 1f)
            }
            else -> return bitmap.ensureArgb8888()
        }
        val transformed = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
        if (transformed !== bitmap) {
            bitmap.recycle()
        }
        return transformed.ensureArgb8888()
    }

    fun Bitmap.ensureArgb8888(): Bitmap {
        if (config == Bitmap.Config.ARGB_8888 && isMutable) return this
        val copy = copy(Bitmap.Config.ARGB_8888, true)
        return copy
    }

    fun scaleToMaxDimension(bitmap: Bitmap, maxDimension: Int): Bitmap {
        val maxSide = max(bitmap.width, bitmap.height)
        if (maxSide <= maxDimension) {
            return bitmap.ensureArgb8888()
        }
        val scale = maxDimension.toDouble() / maxSide
        val targetW = max(1, (bitmap.width * scale).roundToInt())
        val targetH = max(1, (bitmap.height * scale).roundToInt())
        return Bitmap.createScaledBitmap(bitmap, targetW, targetH, true).ensureArgb8888()
    }

    fun bitmapToRgba(bitmap: Bitmap): ByteArray {
        val w = bitmap.width
        val h = bitmap.height
        val argb = IntArray(w * h)
        val safeBitmap = if (bitmap.config == Bitmap.Config.ARGB_8888) bitmap else bitmap.copy(Bitmap.Config.ARGB_8888, false)
        safeBitmap.getPixels(argb, 0, w, 0, 0, w, h)
        if (safeBitmap !== bitmap) safeBitmap.recycle()

        val rgba = ByteArray(w * h * 4)
        for (i in argb.indices) {
            val p = argb[i]
            val out = i * 4
            rgba[out] = ((p ushr 16) and 0xFF).toByte()
            rgba[out + 1] = ((p ushr 8) and 0xFF).toByte()
            rgba[out + 2] = (p and 0xFF).toByte()
            rgba[out + 3] = ((p ushr 24) and 0xFF).toByte()
        }
        return rgba
    }

    fun rgbaToBitmap(rgba: ByteArray, width: Int, height: Int): Bitmap {
        val argb = IntArray(width * height)
        for (i in argb.indices) {
            val idx = i * 4
            val r = rgba[idx].toInt() and 0xFF
            val g = rgba[idx + 1].toInt() and 0xFF
            val b = rgba[idx + 2].toInt() and 0xFF
            val a = rgba[idx + 3].toInt() and 0xFF
            argb[i] = (a shl 24) or (r shl 16) or (g shl 8) or b
        }
        return Bitmap.createBitmap(argb, width, height, Bitmap.Config.ARGB_8888)
    }
}

