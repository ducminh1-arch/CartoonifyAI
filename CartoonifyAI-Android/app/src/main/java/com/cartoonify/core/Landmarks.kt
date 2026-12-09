package com.cartoonify.core

import kotlin.math.PI
import kotlin.math.atan2
import kotlin.math.floor
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min

data class Point2D(val x: Double, val y: Double)

data class BoundingBox(val x: Double, val y: Double, val width: Double, val height: Double)

data class FaceLandmarks(
    val detected: Boolean,
    val boundingBox: BoundingBox,
    val leftEye: Point2D,
    val rightEye: Point2D,
    val noseTip: Point2D,
    val mouthCenter: Point2D,
    val chin: Point2D,
    val forehead: Point2D,
    val angleDeg: Double,
    val confidence: Double
)

data class AlignmentTransform(
    val scale: Double,
    val angleDeg: Double,
    val eyesMidX: Double,
    val eyesMidY: Double,
    val targetSize: Int,
    val targetCenterX: Double,
    val targetCenterY: Double
)

object Landmarks {
    fun computeEyeAngleDeg(leftEye: Point2D, rightEye: Point2D): Double {
        val dx = rightEye.x - leftEye.x
        val dy = rightEye.y - leftEye.y
        val angleDeg = (atan2(dy, dx) * 180.0) / PI
        return jsRound(angleDeg * 10.0) / 10.0
    }

    fun fillMissingLandmarks(
        bbox: BoundingBox,
        leftEye: Point2D? = null,
        rightEye: Point2D? = null,
        noseTip: Point2D? = null,
        mouthCenter: Point2D? = null,
        confidence: Double = 0.96
    ): FaceLandmarks {
        val le = leftEye ?: Point2D(bbox.x + bbox.width * 0.35, bbox.y + bbox.height * 0.37)
        val re = rightEye ?: Point2D(bbox.x + bbox.width * 0.65, bbox.y + bbox.height * 0.37)
        val nose = noseTip ?: Point2D(bbox.x + bbox.width * 0.50, bbox.y + bbox.height * 0.55)
        val mouth = mouthCenter ?: Point2D(bbox.x + bbox.width * 0.50, bbox.y + bbox.height * 0.75)
        val chin = Point2D(bbox.x + bbox.width * 0.50, bbox.y + bbox.height * 0.95)
        val forehead = Point2D(bbox.x + bbox.width * 0.50, bbox.y + bbox.height * 0.08)
        val angleDeg = computeEyeAngleDeg(le, re)

        return FaceLandmarks(
            detected = true,
            boundingBox = bbox,
            leftEye = le,
            rightEye = re,
            noseTip = nose,
            mouthCenter = mouth,
            chin = chin,
            forehead = forehead,
            angleDeg = angleDeg,
            confidence = confidence
        )
    }

    fun estimateFacialGeometry(rgba: ByteArray, width: Int, height: Int): FaceLandmarks {
        val sampleW = 160
        val sampleH = 160

        var sumX = 0.0
        var sumY = 0.0
        var skinCount = 0
        var minX = sampleW
        var maxX = 0
        var minY = sampleH
        var maxY = 0

        val scaleSrcX = width.toDouble() / sampleW
        val scaleSrcY = height.toDouble() / sampleH

        for (y in 0 until sampleH) {
            val srcY = min(height - 1, floor(y * scaleSrcY).toInt())
            for (x in 0 until sampleW) {
                val srcX = min(width - 1, floor(x * scaleSrcX).toInt())
                val idx = (srcY * width + srcX) * 4
                val r = ubyte(rgba[idx]).toDouble()
                val g = ubyte(rgba[idx + 1]).toDouble()
                val b = ubyte(rgba[idx + 2]).toDouble()

                val yVal = 0.299 * r + 0.587 * g + 0.114 * b
                val cb = 128.0 - 0.168736 * r - 0.331264 * g + 0.5 * b
                val cr = 128.0 + 0.5 * r - 0.418688 * g - 0.081312 * b

                val isSkin = cb >= 77.0 && cb <= 135.0 && cr >= 130.0 && cr <= 175.0 && yVal > 40.0
                if (isSkin) {
                    sumX += x
                    sumY += y
                    skinCount++
                    if (x < minX) minX = x
                    if (x > maxX) maxX = x
                    if (y < minY) minY = y
                    if (y > maxY) maxY = y
                }
            }
        }

        val bbox: BoundingBox
        val leftEye: Point2D
        val rightEye: Point2D
        val noseTip: Point2D
        val mouthCenter: Point2D
        val chin: Point2D
        val forehead: Point2D
        var angleDeg = 0.0
        val confidence: Double

        if (skinCount > (sampleW * sampleH * 0.04)) {
            val scaleX = width.toDouble() / sampleW
            val scaleY = height.toDouble() / sampleH

            val centerX = (sumX / skinCount) * scaleX
            val centerY = (sumY / skinCount) * scaleY

            val boxW = max(width * 0.35, min(width * 0.85, (maxX - minX + 20) * scaleX))
            val boxH = max(height * 0.45, min(height * 0.85, (maxY - minY + 20) * scaleY))

            val boxX = max(0.0, min(width - boxW, centerX - boxW / 2.0))
            val boxY = max(0.0, min(height - boxH, centerY - boxH * 0.52))

            bbox = BoundingBox(boxX, boxY, boxW, boxH)
            leftEye = Point2D(boxX + boxW * 0.34, boxY + boxH * 0.36)
            rightEye = Point2D(boxX + boxW * 0.66, boxY + boxH * 0.36)
            noseTip = Point2D(boxX + boxW * 0.50, boxY + boxH * 0.54)
            mouthCenter = Point2D(boxX + boxW * 0.50, boxY + boxH * 0.74)
            chin = Point2D(boxX + boxW * 0.50, boxY + boxH * 0.94)
            forehead = Point2D(boxX + boxW * 0.50, boxY + boxH * 0.08)

            angleDeg = computeEyeAngleDeg(leftEye, rightEye)
            confidence = 0.92
        } else {
            bbox = BoundingBox(
                width * 0.15,
                height * 0.10,
                width * 0.70,
                height * 0.80
            )
            leftEye = Point2D(width * 0.38, height * 0.38)
            rightEye = Point2D(width * 0.62, height * 0.38)
            noseTip = Point2D(width * 0.50, height * 0.53)
            mouthCenter = Point2D(width * 0.50, height * 0.71)
            chin = Point2D(width * 0.50, height * 0.88)
            forehead = Point2D(width * 0.50, height * 0.14)
            confidence = 0.75
        }

        return FaceLandmarks(
            detected = true,
            boundingBox = bbox,
            leftEye = leftEye,
            rightEye = rightEye,
            noseTip = noseTip,
            mouthCenter = mouthCenter,
            chin = chin,
            forehead = forehead,
            angleDeg = angleDeg,
            confidence = confidence
        )
    }

    fun computeAlignmentTransform(landmarks: FaceLandmarks, targetSize: Int = 512): AlignmentTransform {
        val eyesMidX = (landmarks.leftEye.x + landmarks.rightEye.x) / 2.0
        val eyesMidY = (landmarks.leftEye.y + landmarks.rightEye.y) / 2.0
        val eyeDistance = hypot(
            landmarks.rightEye.x - landmarks.leftEye.x,
            landmarks.rightEye.y - landmarks.leftEye.y
        )
        val targetEyeDist = targetSize * 0.31
        val scale = targetEyeDist / max(20.0, eyeDistance)

        return AlignmentTransform(
            scale = scale,
            angleDeg = landmarks.angleDeg,
            eyesMidX = eyesMidX,
            eyesMidY = eyesMidY,
            targetSize = targetSize,
            targetCenterX = targetSize * 0.5,
            targetCenterY = targetSize * 0.40
        )
    }
}

