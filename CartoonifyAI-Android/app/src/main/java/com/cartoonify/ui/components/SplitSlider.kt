package com.cartoonify.ui.components

import android.graphics.Bitmap
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CompareArrows
import androidx.compose.material.icons.filled.Fullscreen
import androidx.compose.material.icons.filled.PictureInPictureAlt
import androidx.compose.material.icons.filled.RotateLeft
import androidx.compose.material.icons.filled.ViewColumn
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.cartoonify.ai.R
import com.cartoonify.core.FaceLandmarks
import com.cartoonify.ui.StudioViewMode
import com.cartoonify.ui.theme.AppColors
import com.cartoonify.ui.theme.AppGradients
import com.cartoonify.ui.theme.AppRadii
import kotlin.math.roundToInt

@Composable
fun SplitSlider(
    originalBitmap: Bitmap?,
    processedBitmap: Bitmap?,
    isTransformed: Boolean,
    viewMode: StudioViewMode,
    onChangeViewMode: (StudioViewMode) -> Unit,
    onRevertToOriginal: () -> Unit,
    showLandmarks: Boolean,
    landmarks: FaceLandmarks?,
    workingImageWidth: Int,
    workingImageHeight: Int
) {
    var sliderFraction by remember { mutableFloatStateOf(0.5f) }

    BoxWithConstraints(
        modifier = Modifier
            .fillMaxWidth()
            .aspectRatio(0.85f)
            .clip(AppRadii.Lg)
            .background(AppColors.BgTertiary)
            .border(1.dp, AppColors.BorderGlassBright, AppRadii.Lg)
    ) {
        val totalWidthDp = maxWidth
        val boxWidthPx = with(LocalDensity.current) { maxWidth.toPx() }
        val boxHeightPx = with(LocalDensity.current) { maxHeight.toPx() }

        if (!isTransformed || processedBitmap == null) {
            if (originalBitmap != null) {
                Image(
                    bitmap = originalBitmap.asImageBitmap(),
                    contentDescription = "Original real photo",
                    modifier = Modifier.fillMaxSize(),
                    contentScale = ContentScale.Crop
                )
            }

            // ORIGINAL PHOTO badge
            Row(
                modifier = Modifier
                    .align(Alignment.TopStart)
                    .padding(14.dp)
                    .clip(AppRadii.Sm)
                    .background(Color(0xBF0A0C14))
                    .border(1.dp, Color(0x26FFFFFF), AppRadii.Sm)
                    .padding(horizontal = 10.dp, vertical = 5.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                Box(
                    modifier = Modifier
                        .size(8.dp)
                        .clip(CircleShape)
                        .background(AppColors.AccentCyan)
                )
                Text(
                    text = stringResource(R.string.badge_original_photo),
                    color = Color.White,
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Bold
                )
            }

            // Guiding prompt
            Box(
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .fillMaxWidth()
                    .padding(16.dp)
                    .clip(RoundedCornerShape(12.dp))
                    .background(Color(0xD10A0C14))
                    .border(1.dp, Color(0x4D00F2FE), RoundedCornerShape(12.dp))
                    .padding(horizontal = 14.dp, vertical = 10.dp),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = stringResource(R.string.prompt_select_style),
                    color = Color.White,
                    fontSize = 13.sp,
                    fontWeight = FontWeight.SemiBold,
                    textAlign = TextAlign.Center
                )
            }
        } else {
            // Transformed state
            val dragModifier = if (viewMode == StudioViewMode.Split) {
                Modifier
                    .pointerInput(boxWidthPx) {
                        detectTapGestures { offset ->
                            sliderFraction = (offset.x / boxWidthPx).coerceIn(0.02f, 0.98f)
                        }
                    }
                    .pointerInput(boxWidthPx) {
                        detectHorizontalDragGestures { change, _ ->
                            change.consume()
                            sliderFraction = (change.position.x / boxWidthPx).coerceIn(0.02f, 0.98f)
                        }
                    }
            } else {
                Modifier
            }

            Box(modifier = Modifier.fillMaxSize().then(dragModifier)) {
                // Full processed cartoon result
                Image(
                    bitmap = processedBitmap.asImageBitmap(),
                    contentDescription = "Cartoonified result",
                    modifier = Modifier.fillMaxSize(),
                    contentScale = ContentScale.Crop
                )

                // Mode A: Split
                if (viewMode == StudioViewMode.Split && originalBitmap != null) {
                    val splitWidthDp = totalWidthDp * sliderFraction
                    Box(
                        modifier = Modifier
                            .width(splitWidthDp)
                            .fillMaxHeight()
                            .clipToBounds()
                    ) {
                        Image(
                            bitmap = originalBitmap.asImageBitmap(),
                            contentDescription = "Original portrait",
                            modifier = Modifier
                                .width(totalWidthDp)
                                .fillMaxHeight(),
                            contentScale = ContentScale.Crop
                        )
                    }

                    // BEFORE / CARTOON labels
                    if (sliderFraction > 0.18f) {
                        Text(
                            text = stringResource(R.string.label_before),
                            color = Color.White,
                            fontSize = 11.sp,
                            fontWeight = FontWeight.ExtraBold,
                            modifier = Modifier
                                .align(Alignment.TopStart)
                                .padding(top = 52.dp, start = 14.dp)
                                .clip(RoundedCornerShape(6.dp))
                                .background(Color(0xB3000000))
                                .border(1.dp, Color(0x26FFFFFF), RoundedCornerShape(6.dp))
                                .padding(horizontal = 8.dp, vertical = 3.dp)
                        )
                    }
                    if (sliderFraction < 0.82f) {
                        Text(
                            text = stringResource(R.string.label_cartoon),
                            color = AppColors.BgPrimary,
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Black,
                            modifier = Modifier
                                .align(Alignment.TopEnd)
                                .padding(top = 52.dp, end = 14.dp)
                                .clip(RoundedCornerShape(6.dp))
                                .background(Color(0xE600F2FE))
                                .padding(horizontal = 8.dp, vertical = 3.dp)
                        )
                    }

                    // Divider line + handle
                    val lineX = (boxWidthPx * sliderFraction).roundToInt()
                    Box(
                        modifier = Modifier
                            .offset { IntOffset(lineX - 1, 0) }
                            .width(2.dp)
                            .fillMaxHeight()
                            .background(AppColors.AccentCyan)
                    )
                    Box(
                        modifier = Modifier
                            .offset { IntOffset(lineX - 18, (boxHeightPx * 0.5f).roundToInt() - 18) }
                            .size(36.dp)
                            .clip(CircleShape)
                            .background(AppColors.AccentCyan)
                            .border(2.dp, Color.White, CircleShape),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.CompareArrows,
                            contentDescription = "Split slider handle",
                            tint = AppColors.BgPrimary,
                            modifier = Modifier.size(18.dp)
                        )
                    }
                }

                // Mode B: Full Cartoon badge
                if (viewMode == StudioViewMode.Cartoon) {
                    Box(
                        modifier = Modifier
                            .align(Alignment.BottomEnd)
                            .padding(16.dp)
                            .clip(AppRadii.Sm)
                            .background(AppGradients.CyanBlue)
                            .padding(horizontal = 10.dp, vertical = 5.dp)
                    ) {
                        Text(
                            text = stringResource(R.string.badge_full_cartoon),
                            color = AppColors.BgPrimary,
                            fontSize = 11.sp,
                            fontWeight = FontWeight.ExtraBold
                        )
                    }
                }

                // Mode C: PiP
                if (viewMode == StudioViewMode.Pip && originalBitmap != null) {
                    Box(
                        modifier = Modifier
                            .align(Alignment.BottomStart)
                            .padding(14.dp)
                            .size(width = 92.dp, height = 112.dp)
                            .clip(RoundedCornerShape(12.dp))
                            .border(2.dp, AppColors.AccentCyan, RoundedCornerShape(12.dp))
                            .background(AppColors.BgPrimary)
                    ) {
                        Image(
                            bitmap = originalBitmap.asImageBitmap(),
                            contentDescription = "Original PiP",
                            modifier = Modifier.fillMaxSize(),
                            contentScale = ContentScale.Crop
                        )
                        Text(
                            text = stringResource(R.string.badge_pip_original),
                            color = Color.White,
                            fontSize = 9.sp,
                            fontWeight = FontWeight.ExtraBold,
                            modifier = Modifier
                                .align(Alignment.BottomCenter)
                                .fillMaxWidth()
                                .background(Color(0xB30A0C14))
                                .padding(vertical = 2.dp),
                            textAlign = TextAlign.Center
                        )
                    }
                }

                // Landmark Visualizer Overlay
                if (showLandmarks && landmarks != null && landmarks.detected) {
                    LandmarkVisualizerOverlay(
                        landmarks = landmarks,
                        imageWidth = workingImageWidth,
                        imageHeight = workingImageHeight
                    )
                }

                // Top Floating Control Bar
                Row(
                    modifier = Modifier
                        .align(Alignment.TopCenter)
                        .fillMaxWidth()
                        .padding(12.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(
                        modifier = Modifier
                            .clip(RoundedCornerShape(10.dp))
                            .background(Color(0xCC0A0C14))
                            .border(1.dp, Color(0x26FFFFFF), RoundedCornerShape(10.dp))
                            .padding(3.dp),
                        horizontalArrangement = Arrangement.spacedBy(2.dp)
                    ) {
                        ViewModeChip(
                            label = stringResource(R.string.mode_split),
                            icon = Icons.Default.ViewColumn,
                            active = viewMode == StudioViewMode.Split,
                            onClick = { onChangeViewMode(StudioViewMode.Split) }
                        )
                        ViewModeChip(
                            label = stringResource(R.string.mode_cartoon),
                            icon = Icons.Default.Fullscreen,
                            active = viewMode == StudioViewMode.Cartoon,
                            onClick = { onChangeViewMode(StudioViewMode.Cartoon) }
                        )
                        ViewModeChip(
                            label = stringResource(R.string.mode_pip),
                            icon = Icons.Default.PictureInPictureAlt,
                            active = viewMode == StudioViewMode.Pip,
                            onClick = { onChangeViewMode(StudioViewMode.Pip) }
                        )
                    }

                    Row(
                        modifier = Modifier
                            .clip(RoundedCornerShape(10.dp))
                            .background(Color(0xCC0A0C14))
                            .border(1.dp, Color(0x26FFFFFF), RoundedCornerShape(10.dp))
                            .clickable(onClick = onRevertToOriginal)
                            .padding(horizontal = 9.dp, vertical = 6.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.RotateLeft,
                            contentDescription = null,
                            tint = AppColors.AccentCyan,
                            modifier = Modifier.size(13.dp)
                        )
                        Text(
                            text = stringResource(R.string.btn_original_short),
                            color = Color.White,
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun ViewModeChip(
    label: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    active: Boolean,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .clip(RoundedCornerShape(7.dp))
            .background(if (active) AppColors.AccentCyan else Color.Transparent)
            .clickable(onClick = onClick)
            .padding(horizontal = 8.dp, vertical = 4.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(4.dp)
    ) {
        Icon(
            imageVector = icon,
            contentDescription = label,
            tint = if (active) AppColors.BgPrimary else Color.White,
            modifier = Modifier.size(13.dp)
        )
        Text(
            text = label,
            color = if (active) AppColors.BgPrimary else Color.White,
            fontSize = 11.sp,
            fontWeight = FontWeight.Bold
        )
    }
}

@Composable
private fun LandmarkVisualizerOverlay(
    landmarks: FaceLandmarks,
    imageWidth: Int,
    imageHeight: Int
) {
    Canvas(modifier = Modifier.fillMaxSize()) {
        if (imageWidth <= 0 || imageHeight <= 0) return@Canvas
        val sx = size.width / imageWidth.toFloat()
        val sy = size.height / imageHeight.toFloat()

        val bx = landmarks.boundingBox.x.toFloat() * sx
        val by = landmarks.boundingBox.y.toFloat() * sy
        val bw = landmarks.boundingBox.width.toFloat() * sx
        val bh = landmarks.boundingBox.height.toFloat() * sy

        // Dashed bounding box
        drawRect(
            color = AppColors.AccentCyan,
            topLeft = Offset(bx, by),
            size = Size(bw, bh),
            style = Stroke(width = 4f, pathEffect = PathEffect.dashPathEffect(floatArrayOf(12f, 8f)))
        )

        // Corner accents
        val cornerLen = 28f
        val green = AppColors.AccentMint
        drawLine(green, Offset(bx, by + cornerLen), Offset(bx, by), strokeWidth = 6f)
        drawLine(green, Offset(bx, by), Offset(bx + cornerLen, by), strokeWidth = 6f)
        drawLine(green, Offset(bx + bw - cornerLen, by), Offset(bx + bw, by), strokeWidth = 6f)
        drawLine(green, Offset(bx + bw, by), Offset(bx + bw, by + cornerLen), strokeWidth = 6f)
        drawLine(green, Offset(bx, by + bh - cornerLen), Offset(bx, by + bh), strokeWidth = 6f)
        drawLine(green, Offset(bx, by + bh), Offset(bx + cornerLen, by + bh), strokeWidth = 6f)
        drawLine(green, Offset(bx + bw - cornerLen, by + bh), Offset(bx + bw, by + bh), strokeWidth = 6f)
        drawLine(green, Offset(bx + bw, by + bh), Offset(bx + bw, by + bh - cornerLen), strokeWidth = 6f)

        // Eye alignment axis
        val lx = landmarks.leftEye.x.toFloat() * sx
        val ly = landmarks.leftEye.y.toFloat() * sy
        val rx = landmarks.rightEye.x.toFloat() * sx
        val ry = landmarks.rightEye.y.toFloat() * sy
        drawLine(
            color = AppColors.AccentPink,
            start = Offset(lx - 30f, ly),
            end = Offset(rx + 30f, ry),
            strokeWidth = 4f,
            pathEffect = PathEffect.dashPathEffect(floatArrayOf(6f, 6f))
        )

        val pts = listOf(
            landmarks.leftEye to AppColors.AccentCyan,
            landmarks.rightEye to AppColors.AccentCyan,
            landmarks.noseTip to AppColors.AccentMint,
            landmarks.mouthCenter to AppColors.AccentError,
            landmarks.chin to AppColors.AccentGold,
            landmarks.forehead to AppColors.AccentPurple
        )
        pts.forEach { (pt, color) ->
            val c = Offset(pt.x.toFloat() * sx, pt.y.toFloat() * sy)
            drawCircle(color = color.copy(alpha = 0.35f), radius = 14f, center = c)
            drawCircle(color = Color.White, radius = 7f, center = c)
            drawCircle(color = color, radius = 7f, center = c, style = Stroke(width = 3f))
        }
    }
}

