package com.cartoonify.ui.screens

import android.graphics.Bitmap
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoFixHigh
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.Download
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material.icons.filled.KeyboardArrowUp
import androidx.compose.material.icons.filled.RotateLeft
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.Tune
import androidx.compose.material.icons.filled.Upload
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.cartoonify.ai.R
import com.cartoonify.data.SamplePortraits
import com.cartoonify.inference.ImageUtils
import com.cartoonify.ui.StudioUiState
import com.cartoonify.ui.StudioViewModel
import com.cartoonify.ui.components.BackgroundSelector
import com.cartoonify.ui.components.SplitSlider
import com.cartoonify.ui.components.StyleSelector
import com.cartoonify.ui.components.TuningPanel
import com.cartoonify.ui.theme.AppColors
import com.cartoonify.ui.theme.AppGradients
import com.cartoonify.ui.theme.AppRadii
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

@Composable
fun StudioScreen(
    state: StudioUiState,
    viewModel: StudioViewModel
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()

    val photoPicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickVisualMedia()
    ) { uri ->
        if (uri != null) {
            viewModel.onPhotoUploaded(uri)
        }
    }

    val sampleThumbnails = remember { mutableStateOf<Map<String, Bitmap>>(emptyMap()) }
    LaunchedEffect(Unit) {
        val loaded = withContext(Dispatchers.IO) {
            SamplePortraits.ALL.associate { p ->
                p.id to ImageUtils.scaleToMaxDimension(
                    ImageUtils.decodeAssetBitmap(context, p.url),
                    160
                )
            }
        }
        sampleThumbnails.value = loaded
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(bottom = 20.dp)
    ) {
        // Top Quick Actions Bar
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp, vertical = 10.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            QuickActionPill(
                label = stringResource(R.string.btn_upload_photo),
                icon = Icons.Default.Upload,
                highlighted = false,
                onClick = {
                    photoPicker.launch(
                        PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)
                    )
                }
            )
            QuickActionPill(
                label = stringResource(R.string.btn_camera),
                icon = Icons.Default.CameraAlt,
                highlighted = false,
                onClick = { viewModel.setCameraOpen(true) }
            )
            if (state.isTransformed) {
                QuickActionPill(
                    label = stringResource(R.string.btn_original_photo),
                    icon = Icons.Default.RotateLeft,
                    highlighted = true,
                    onClick = { viewModel.revertToOriginal() }
                )
            }
        }

        // Main Photo Canvas Container
        Box(modifier = Modifier.padding(horizontal = 16.dp)) {
            SplitSlider(
                originalBitmap = state.originalBitmap,
                processedBitmap = state.processedBitmap,
                isTransformed = state.isTransformed,
                viewMode = state.viewMode,
                onChangeViewMode = { viewModel.setViewMode(it) },
                onRevertToOriginal = { viewModel.revertToOriginal() },
                showLandmarks = state.tuningParams.showLandmarks,
                landmarks = state.landmarks,
                workingImageWidth = state.workingSourceBitmap?.width ?: state.originalBitmap?.width ?: 0,
                workingImageHeight = state.workingSourceBitmap?.height ?: state.originalBitmap?.height ?: 0
            )

            // Processing Overlay
            if (state.isProcessing) {
                Box(
                    modifier = Modifier
                        .matchParentSize()
                        .clip(AppRadii.Lg)
                        .background(Color(0xD90A0C14)),
                    contentAlignment = Alignment.Center
                ) {
                    Column(
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(10.dp),
                        modifier = Modifier.padding(24.dp)
                    ) {
                        CircularProgressIndicator(
                            color = AppColors.AccentCyan,
                            strokeWidth = 3.dp,
                            modifier = Modifier.size(38.dp)
                        )
                        Text(
                            text = state.progressMessage.ifBlank { stringResource(R.string.processing_title) },
                            color = Color.White,
                            fontSize = 14.sp,
                            fontWeight = FontWeight.Bold,
                            textAlign = TextAlign.Center
                        )
                        LinearProgressIndicator(
                            progress = { state.progressPercent / 100f },
                            modifier = Modifier
                                .width(220.dp)
                                .height(6.dp)
                                .clip(RoundedCornerShape(3.dp)),
                            color = AppColors.AccentCyan,
                            trackColor = Color(0x1AFFFFFF)
                        )
                        Text(
                            text = stringResource(R.string.processing_offline_suffix, state.progressPercent),
                            color = AppColors.TextSecondary,
                            fontSize = 11.sp
                        )
                    }
                }
            }
        }

        Spacer(Modifier.height(12.dp))

        // Demo Portraits Quick Switcher
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = stringResource(R.string.section_demo_portraits),
                color = AppColors.TextMuted,
                fontSize = 11.sp,
                fontWeight = FontWeight.Bold
            )
            Text(
                text = state.selectedPortrait.title,
                color = AppColors.TextSecondary,
                fontSize = 11.sp,
                maxLines = 1
            )
        }
        Spacer(Modifier.height(8.dp))
        LazyRow(
            contentPadding = PaddingValues(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            items(SamplePortraits.ALL, key = { it.id }) { p ->
                val isCurrent = state.selectedPortrait.id == p.id
                Box(
                    modifier = Modifier
                        .size(64.dp)
                        .clip(AppRadii.Md)
                        .border(
                            width = if (isCurrent) 2.dp else 1.dp,
                            color = if (isCurrent) AppColors.AccentCyan else AppColors.BorderGlass,
                            shape = AppRadii.Md
                        )
                        .clickable { viewModel.selectPortrait(p.toPortraitSource()) }
                ) {
                    sampleThumbnails.value[p.id]?.let { thumb ->
                        Image(
                            bitmap = thumb.asImageBitmap(),
                            contentDescription = p.title,
                            modifier = Modifier.fillMaxSize(),
                            contentScale = ContentScale.Crop
                        )
                    }
                    if (isCurrent) {
                        Text(
                            text = stringResource(R.string.badge_current_portrait),
                            color = AppColors.BgPrimary,
                            fontSize = 9.sp,
                            fontWeight = FontWeight.ExtraBold,
                            textAlign = TextAlign.Center,
                            modifier = Modifier
                                .align(Alignment.BottomCenter)
                                .fillMaxWidth()
                                .background(Color(0xD900F2FE))
                                .padding(vertical = 1.dp)
                        )
                    }
                }
            }
        }

        Spacer(Modifier.height(12.dp))

        // Style Browser Carousel
        Row(
            modifier = Modifier.padding(horizontal = 16.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            Icon(
                imageVector = Icons.Default.AutoFixHigh,
                contentDescription = null,
                tint = AppColors.AccentCyan,
                modifier = Modifier.size(14.dp)
            )
            Text(
                text = stringResource(R.string.section_choose_style),
                color = AppColors.TextMuted,
                fontSize = 11.sp,
                fontWeight = FontWeight.Bold
            )
        }

        StyleSelector(
            currentStyleId = state.currentStyleId,
            onSelectStyle = { viewModel.selectStyle(it) }
        )

        // Background Selector
        if (state.isTransformed) {
            BackgroundSelector(
                currentTemplateId = state.backgroundTemplate,
                onSelectTemplate = { viewModel.selectBackground(it) }
            )
        }

        // Tuning Accordion
        if (state.isTransformed) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp, vertical = 6.dp)
                    .clip(AppRadii.Md)
                    .background(AppColors.BgGlass)
                    .border(1.dp, AppColors.BorderGlass, AppRadii.Md)
                    .clickable { viewModel.toggleShowTuning() }
                    .padding(horizontal = 14.dp, vertical = 12.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.Tune,
                        contentDescription = null,
                        tint = AppColors.AccentCyan,
                        modifier = Modifier.size(16.dp)
                    )
                    Text(
                        text = stringResource(R.string.btn_adjust_tuning),
                        color = AppColors.TextPrimary,
                        fontSize = 13.sp,
                        fontWeight = FontWeight.Bold
                    )
                }
                Icon(
                    imageVector = if (state.showTuning) Icons.Default.KeyboardArrowUp else Icons.Default.KeyboardArrowDown,
                    contentDescription = null,
                    tint = AppColors.TextSecondary,
                    modifier = Modifier.size(18.dp)
                )
            }
        }

        if (state.showTuning && state.isTransformed) {
            TuningPanel(
                params = state.tuningParams,
                onUpdateParam = { viewModel.updateTuningParam(it) },
                onResetParams = { viewModel.resetTuningParams() },
                styleId = state.currentStyleId,
                diagnostics = state.diagnostics
            )
        }

        Spacer(Modifier.height(10.dp))

        // Main Action Buttons: Share & Save
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            GradientActionButton(
                label = stringResource(R.string.btn_share),
                icon = Icons.Default.Share,
                brush = AppGradients.SharePurple,
                enabled = !state.isProcessing,
                onClick = {
                    scope.launch {
                        val intent = viewModel.buildShareIntent()
                        if (intent != null) {
                            context.startActivity(intent)
                        }
                    }
                }
            )
            GradientActionButton(
                label = stringResource(R.string.btn_save_library),
                icon = Icons.Default.Download,
                brush = AppGradients.SavePurple,
                enabled = !state.isProcessing,
                onClick = { viewModel.saveToLibrary() }
            )
        }
    }
}

@Composable
private fun QuickActionPill(
    label: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    highlighted: Boolean,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .clip(AppRadii.Pill)
            .background(AppColors.BgGlass)
            .border(
                1.dp,
                if (highlighted) Color(0x6600F2FE) else AppColors.BorderGlass,
                AppRadii.Pill
            )
            .clickable(onClick = onClick)
            .padding(horizontal = 12.dp, vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(6.dp)
    ) {
        Icon(
            imageVector = icon,
            contentDescription = label,
            tint = if (highlighted) AppColors.AccentCyan else Color.White,
            modifier = Modifier.size(15.dp)
        )
        Text(
            text = label,
            color = if (highlighted) AppColors.AccentCyan else Color.White,
            fontSize = 12.sp,
            fontWeight = FontWeight.SemiBold
        )
    }
}

@Composable
private fun GradientActionButton(
    label: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    brush: Brush,
    enabled: Boolean,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(AppRadii.Md)
            .background(brush)
            .clickable(enabled = enabled, onClick = onClick)
            .padding(vertical = 14.dp),
        horizontalArrangement = Arrangement.Center,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = Color.White,
            modifier = Modifier.size(18.dp)
        )
        Spacer(Modifier.width(8.dp))
        Text(
            text = label,
            color = Color.White,
            fontSize = 15.sp,
            fontWeight = FontWeight.Bold
        )
    }
}

