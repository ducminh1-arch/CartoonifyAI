package com.cartoonify.inference

import android.graphics.Bitmap
import android.util.Log
import com.cartoonify.core.CaricatureWarp
import com.cartoonify.core.ColorBoost
import com.cartoonify.core.FaceLandmarks
import com.cartoonify.core.StyleFilter
import com.cartoonify.core.Styles
import com.cartoonify.draw.BackgroundRenderer
import com.cartoonify.draw.OverlayRenderer
import com.cartoonify.face.FaceDetectorEngine
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlin.math.abs
import kotlin.math.max

data class CartoonifyOptions(
    val styleId: String = "anime",
    val warpFactor: Float = 0.2f,
    val chinTaper: Float = 0.2f,
    val eyeMagnify: Float = 0.2f,
    val enableFaceAlign: Boolean = true,
    val backgroundTemplate: String = "none",
    val lineStrength: Float = 0.75f,
    val saturation: Float = 1.35f,
    val brightness: Float = 1.05f,
    val overlayPosterBadge: Boolean = true,
    val overlayActionBox: Boolean = true,
    val maxDimension: Int = 1080,
    val useNnapi: Boolean = false
)

data class CartoonifyDiagnostics(
    val detected: Boolean,
    val angleDeg: Double,
    val confidence: Double,
    val detectorName: String
)

data class CartoonifyResult(
    val resultBitmap: Bitmap,
    val workingSourceBitmap: Bitmap,
    val landmarks: FaceLandmarks?,
    val diagnostics: CartoonifyDiagnostics,
    val processingTimeMs: Long,
    val modelUsed: String,
    val delegateUsed: String,
    val usedClassicFallback: Boolean
)

class CartoonProcessor(
    private val onnxEngine: OnnxInferenceEngine,
    private val faceDetector: FaceDetectorEngine
) {

    suspend fun processCartoonify(
        sourceBitmap: Bitmap,
        options: CartoonifyOptions,
        onProgress: ((String, Int) -> Unit)? = null
    ): CartoonifyResult = withContext(Dispatchers.Default) {
        val startNs = System.nanoTime()
        val style = Styles.findById(options.styleId)
            ?: throw IllegalArgumentException("Unknown styleId: ${options.styleId}")

        // Step 1: Scale so longer side <= maxDimension
        onProgress?.invoke("Scaling image...", 10)
        var baseBitmap = ImageUtils.scaleToMaxDimension(sourceBitmap, options.maxDimension)
        var width = baseBitmap.width
        var height = baseBitmap.height
        var rgba = ImageUtils.bitmapToRgba(baseBitmap)

        // Step 2: Face detection + optional tilt alignment
        onProgress?.invoke("Detecting face landmarks...", 20)
        var (landmarks, detectorName) = faceDetector.detectFaceLandmarks(baseBitmap, rgba)

        if (options.enableFaceAlign && landmarks.detected && abs(landmarks.angleDeg) > 1.2) {
            onProgress?.invoke("Aligning face (${landmarks.angleDeg}°)...", 30)
            val aligned = faceDetector.alignAndCropFace(baseBitmap, landmarks, max(width, height))
            baseBitmap = aligned.alignedBitmap
            width = baseBitmap.width
            height = baseBitmap.height
            rgba = ImageUtils.bitmapToRgba(baseBitmap)
            val reDetected = faceDetector.detectFaceLandmarks(baseBitmap, rgba)
            landmarks = reDetected.first
            detectorName = reDetected.second
        }

        // Step 3: Caricature warp
        val warpedRgba = if (
            options.warpFactor > 0.05f ||
            options.chinTaper > 0.05f ||
            options.eyeMagnify > 0.05f ||
            options.styleId == "caricature"
        ) {
            onProgress?.invoke("Applying caricature warp...", 40)
            CaricatureWarp.applyCaricatureWarp(
                srcPixels = rgba,
                width = width,
                height = height,
                warpFactor = options.warpFactor.toDouble(),
                chinTaper = options.chinTaper.toDouble(),
                eyeMagnify = options.eyeMagnify.toDouble(),
                landmarks = landmarks
            )
        } else {
            rgba
        }

        // Step 4: AI inference or classic filter
        var modelUsed = "Classic Filter (Kuwahara + Sobel)"
        var delegateUsed = "CPU (Kotlin)"
        var usedClassicFallback = false

        val styledRgba: ByteArray = if (style.usesAi) {
            try {
                val inf = onnxEngine.runInference(
                    rgba = warpedRgba,
                    width = width,
                    height = height,
                    model = style.aiModel,
                    useNnapi = options.useNnapi,
                    onProgress = onProgress
                )
                modelUsed = "${inf.modelFileName} (${inf.inputWidth}×${inf.inputHeight})"
                delegateUsed = inf.delegate
                onProgress?.invoke("Enhancing colors...", 88)
                ColorBoost.applyCartoonColorBoost(inf.rgba, width, height, style.id)
            } catch (e: Exception) {
                Log.w(TAG, "AI inference failed for ${style.id}, falling back to classic filter: ${e.message}", e)
                usedClassicFallback = true
                modelUsed = "Classic Filter Fallback"
                delegateUsed = "CPU (Kotlin)"
                onProgress?.invoke("Applying classic filter fallback...", 75)
                StyleFilter.applyClassicFilters(
                    src = warpedRgba,
                    width = width,
                    height = height,
                    styleId = style.id,
                    lineStrength = options.lineStrength.toDouble(),
                    saturation = options.saturation.toDouble(),
                    brightness = options.brightness.toDouble()
                )
            }
        } else {
            onProgress?.invoke("Applying classic cartoon filter...", 65)
            StyleFilter.applyClassicFilters(
                src = warpedRgba,
                width = width,
                height = height,
                styleId = style.id,
                lineStrength = options.lineStrength.toDouble(),
                saturation = options.saturation.toDouble(),
                brightness = options.brightness.toDouble()
            )
        }

        // Step 5: Background Template Composition
        val styledBitmap = ImageUtils.rgbaToBitmap(styledRgba, width, height)
        val compositedBitmap = if (options.backgroundTemplate.isNotBlank() && options.backgroundTemplate != "none") {
            onProgress?.invoke("Compositing background...", 92)
            val comp = BackgroundRenderer.compositeWithBackground(styledBitmap, options.backgroundTemplate)
            if (comp !== styledBitmap) styledBitmap.recycle()
            comp
        } else {
            styledBitmap
        }

        // Step 6: Style-specific graphical overlays
        onProgress?.invoke("Adding style overlay...", 96)
        val resultBitmap = OverlayRenderer.applyStyleOverlay(
            source = compositedBitmap,
            styleId = style.id,
            overlayPosterBadge = options.overlayPosterBadge,
            overlayActionBox = options.overlayActionBox
        )
        if (resultBitmap !== compositedBitmap) compositedBitmap.recycle()

        // Step 7: Return result & diagnostics
        onProgress?.invoke("Finalizing...", 100)
        val elapsedMs = (System.nanoTime() - startNs) / 1_000_000L

        Log.i(
            TAG,
            "Processed style=${style.id} (${width}x${height}) in ${elapsedMs}ms | model=$modelUsed | delegate=$delegateUsed | face=${landmarks.detected} (${landmarks.angleDeg}°)"
        )

        CartoonifyResult(
            resultBitmap = resultBitmap,
            workingSourceBitmap = baseBitmap,
            landmarks = landmarks,
            diagnostics = CartoonifyDiagnostics(
                detected = landmarks.detected,
                angleDeg = landmarks.angleDeg,
                confidence = landmarks.confidence,
                detectorName = detectorName
            ),
            processingTimeMs = elapsedMs,
            modelUsed = modelUsed,
            delegateUsed = delegateUsed,
            usedClassicFallback = usedClassicFallback
        )
    }

    companion object {
        private const val TAG = "CartoonifyAI"
    }
}

