package com.cartoonify.face

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.util.Log
import com.cartoonify.core.BoundingBox
import com.cartoonify.core.FaceLandmarks
import com.cartoonify.core.Landmarks
import com.cartoonify.core.Point2D
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.Face
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetectorOptions
import com.google.mlkit.vision.face.FaceLandmark
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlin.coroutines.resume

data class AlignedFaceResult(
    val alignedBitmap: Bitmap,
    val scale: Double,
    val angleDeg: Double
)

class FaceDetectorEngine {

    private val options = FaceDetectorOptions.Builder()
        .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_FAST)
        .setLandmarkMode(FaceDetectorOptions.LANDMARK_MODE_ALL)
        .build()

    private val detector by lazy { FaceDetection.getClient(options) }

    suspend fun detectFaceLandmarks(bitmap: Bitmap, rgba: ByteArray): Pair<FaceLandmarks, String> {
        val mlKitFaces = detectWithMlKit(bitmap)
        val largestFace = mlKitFaces.maxByOrNull {
            it.boundingBox.width().toLong() * it.boundingBox.height().toLong()
        }

        if (largestFace != null) {
            val rect = largestFace.boundingBox
            val bbox = BoundingBox(
                x = rect.left.toDouble(),
                y = rect.top.toDouble(),
                width = rect.width().toDouble(),
                height = rect.height().toDouble()
            )

            val eyeA = largestFace.getLandmark(FaceLandmark.LEFT_EYE)?.position
            val eyeB = largestFace.getLandmark(FaceLandmark.RIGHT_EYE)?.position
            val eyePoints = listOfNotNull(eyeA, eyeB)
                .map { Point2D(it.x.toDouble(), it.y.toDouble()) }
                .sortedBy { it.x }

            val leftEye = eyePoints.getOrNull(0)
            val rightEye = eyePoints.getOrNull(1)
            val noseTip = largestFace.getLandmark(FaceLandmark.NOSE_BASE)?.position
                ?.let { Point2D(it.x.toDouble(), it.y.toDouble()) }
            val mouthCenter = largestFace.getLandmark(FaceLandmark.MOUTH_BOTTOM)?.position
                ?.let { Point2D(it.x.toDouble(), it.y.toDouble()) }

            val landmarks = Landmarks.fillMissingLandmarks(
                bbox = bbox,
                leftEye = leftEye,
                rightEye = rightEye,
                noseTip = noseTip,
                mouthCenter = mouthCenter,
                confidence = 0.96
            )
            return landmarks to "ML Kit Face Detection"
        }

        Log.d(TAG, "ML Kit found no face; using YCbCr heuristic fallback")
        return Landmarks.estimateFacialGeometry(rgba, bitmap.width, bitmap.height) to "Heuristic YCbCr Fallback"
    }

    private suspend fun detectWithMlKit(bitmap: Bitmap): List<Face> =
        suspendCancellableCoroutine { cont ->
            try {
                val image = InputImage.fromBitmap(bitmap, 0)
                detector.process(image)
                    .addOnSuccessListener { faces ->
                        if (cont.isActive) cont.resume(faces)
                    }
                    .addOnFailureListener { e ->
                        Log.w(TAG, "ML Kit face detection failed: ${e.message}")
                        if (cont.isActive) cont.resume(emptyList())
                    }
            } catch (e: Exception) {
                Log.w(TAG, "ML Kit exception: ${e.message}")
                if (cont.isActive) cont.resume(emptyList())
            }
        }

    fun alignAndCropFace(
        sourceBitmap: Bitmap,
        landmarks: FaceLandmarks,
        targetSize: Int = 512
    ): AlignedFaceResult {
        val transform = Landmarks.computeAlignmentTransform(landmarks, targetSize)
        val outBitmap = Bitmap.createBitmap(targetSize, targetSize, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(outBitmap)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)

        canvas.save()
        canvas.translate(transform.targetCenterX.toFloat(), transform.targetCenterY.toFloat())
        canvas.rotate(-transform.angleDeg.toFloat())
        canvas.scale(transform.scale.toFloat(), transform.scale.toFloat())
        canvas.translate(-transform.eyesMidX.toFloat(), -transform.eyesMidY.toFloat())
        canvas.drawBitmap(sourceBitmap, 0f, 0f, paint)
        canvas.restore()

        return AlignedFaceResult(
            alignedBitmap = outBitmap,
            scale = transform.scale,
            angleDeg = transform.angleDeg
        )
    }

    fun close() {
        runCatching { detector.close() }
    }

    companion object {
        private const val TAG = "FaceDetectorEngine"
    }
}

