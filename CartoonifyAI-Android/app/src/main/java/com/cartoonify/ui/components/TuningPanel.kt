package com.cartoonify.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CenterFocusStrong
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Tune
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CheckboxDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.cartoonify.ai.R
import com.cartoonify.core.TuningParams
import com.cartoonify.inference.CartoonifyDiagnostics
import com.cartoonify.ui.theme.AppColors
import com.cartoonify.ui.theme.AppRadii
import kotlin.math.roundToInt

@Composable
fun TuningPanel(
    params: TuningParams,
    onUpdateParam: ((TuningParams) -> TuningParams) -> Unit,
    onResetParams: () -> Unit,
    styleId: String?,
    diagnostics: CartoonifyDiagnostics?
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 6.dp)
            .clip(AppRadii.Md)
            .background(AppColors.BgGlass)
            .border(1.dp, AppColors.BorderGlass, AppRadii.Md)
            .padding(14.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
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
                    modifier = Modifier.size(18.dp)
                )
                Text(
                    text = stringResource(R.string.tuning_title),
                    color = Color.White,
                    fontSize = 13.sp,
                    fontWeight = FontWeight.ExtraBold
                )
            }
            Row(
                modifier = Modifier
                    .clickable(onClick = onResetParams)
                    .padding(4.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                Icon(
                    imageVector = Icons.Default.Refresh,
                    contentDescription = "Reset",
                    tint = AppColors.TextMuted,
                    modifier = Modifier.size(13.dp)
                )
                Text(
                    text = stringResource(R.string.tuning_reset),
                    color = AppColors.TextMuted,
                    fontSize = 12.sp
                )
            }
        }

        if (diagnostics != null) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(8.dp))
                    .background(Color(0x1400F2FE))
                    .border(1.dp, Color(0x4000F2FE), RoundedCornerShape(8.dp))
                    .padding(horizontal = 10.dp, vertical = 8.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.CenterFocusStrong,
                        contentDescription = null,
                        tint = AppColors.AccentCyan,
                        modifier = Modifier.size(14.dp)
                    )
                    Text(
                        text = "${diagnostics.detectorName}:",
                        color = Color.White,
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold
                    )
                }
                Text(
                    text = if (diagnostics.detected) {
                        "✓ Active · Tilt ${diagnostics.angleDeg}°"
                    } else {
                        "Default Anchors"
                    },
                    color = AppColors.AccentMint,
                    fontSize = 11.sp,
                    fontWeight = FontWeight.ExtraBold
                )
            }
        }

        TuningSliderRow(
            label = stringResource(R.string.tuning_warp_label),
            value = params.warpFactor,
            valueRange = 0f..1f,
            steps = 19,
            onValueChange = { v -> onUpdateParam { it.copy(warpFactor = v) } }
        )

        TuningSliderRow(
            label = stringResource(R.string.tuning_eye_label),
            value = params.eyeMagnify,
            valueRange = 0f..0.8f,
            steps = 15,
            onValueChange = { v -> onUpdateParam { it.copy(eyeMagnify = v) } }
        )

        TuningSliderRow(
            label = stringResource(R.string.tuning_chin_label),
            value = params.chinTaper,
            valueRange = 0f..0.8f,
            steps = 15,
            onValueChange = { v -> onUpdateParam { it.copy(chinTaper = v) } }
        )

        TuningSliderRow(
            label = stringResource(R.string.tuning_line_label),
            value = params.lineStrength,
            valueRange = 0.1f..1.5f,
            steps = 27,
            onValueChange = { v -> onUpdateParam { it.copy(lineStrength = v) } }
        )

        TuningSliderRow(
            label = stringResource(R.string.tuning_sat_label),
            value = params.saturation,
            valueRange = 0.8f..2.0f,
            steps = 23,
            onValueChange = { v -> onUpdateParam { it.copy(saturation = v) } }
        )

        HorizontalDivider(color = AppColors.BorderGlass)

        TuningToggleRow(
            label = stringResource(R.string.tuning_toggle_align),
            checked = params.enableFaceAlign,
            accentColor = AppColors.AccentCyan,
            onCheckedChange = { c -> onUpdateParam { it.copy(enableFaceAlign = c) } }
        )

        TuningToggleRow(
            label = stringResource(R.string.tuning_toggle_landmarks),
            checked = params.showLandmarks,
            accentColor = AppColors.AccentMint,
            onCheckedChange = { c -> onUpdateParam { it.copy(showLandmarks = c) } }
        )

        if (styleId == "game_poster") {
            TuningToggleRow(
                label = stringResource(R.string.tuning_toggle_poster),
                checked = params.overlayPosterBadge,
                accentColor = AppColors.AccentCyan,
                onCheckedChange = { c -> onUpdateParam { it.copy(overlayPosterBadge = c) } }
            )
        }

        if (styleId == "action_figure") {
            TuningToggleRow(
                label = stringResource(R.string.tuning_toggle_action),
                checked = params.overlayActionBox,
                accentColor = AppColors.AccentCyan,
                onCheckedChange = { c -> onUpdateParam { it.copy(overlayActionBox = c) } }
            )
        }
    }
}

@Composable
private fun TuningSliderRow(
    label: String,
    value: Float,
    valueRange: ClosedFloatingPointRange<Float>,
    steps: Int,
    onValueChange: (Float) -> Unit
) {
    Column {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Text(text = label, color = AppColors.TextSecondary, fontSize = 12.sp)
            Text(
                text = "${(value * 100f).roundToInt()}%",
                color = AppColors.AccentCyan,
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold
            )
        }
        Slider(
            value = value.coerceIn(valueRange),
            onValueChange = onValueChange,
            valueRange = valueRange,
            steps = steps,
            colors = SliderDefaults.colors(
                thumbColor = AppColors.AccentCyan,
                activeTrackColor = AppColors.AccentCyan,
                inactiveTrackColor = Color(0x26FFFFFF)
            )
        )
    }
}

@Composable
private fun TuningToggleRow(
    label: String,
    checked: Boolean,
    accentColor: Color,
    onCheckedChange: (Boolean) -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onCheckedChange(!checked) },
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Checkbox(
            checked = checked,
            onCheckedChange = onCheckedChange,
            colors = CheckboxDefaults.colors(
                checkedColor = accentColor,
                checkmarkColor = AppColors.BgPrimary,
                uncheckedColor = AppColors.TextSecondary
            )
        )
        Text(text = label, color = Color.White, fontSize = 12.sp)
    }
}

