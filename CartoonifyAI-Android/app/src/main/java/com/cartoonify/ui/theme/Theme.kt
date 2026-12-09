package com.cartoonify.ui.theme

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.cartoonify.ai.R

object AppColors {
    val BgPrimary = Color(0xFF0A0C14)
    val BgSecondary = Color(0xFF121526)
    val BgTertiary = Color(0xFF1B2038)
    val BgGlass = Color(0xB8161A2C)       // rgba(22, 26, 44, 0.72)
    val BgGlassHeavy = Color(0xE00E111E)  // rgba(14, 17, 30, 0.88)

    val BorderGlass = Color(0x14FFFFFF)       // rgba(255, 255, 255, 0.08)
    val BorderGlassBright = Color(0x2EFFFFFF) // rgba(255, 255, 255, 0.18)

    val AccentCyan = Color(0xFF00F2FE)
    val AccentBlue = Color(0xFF4FACFE)
    val AccentPurple = Color(0xFF7928CA)
    val AccentPink = Color(0xFFFF007F)
    val AccentGold = Color(0xFFFFB703)
    val AccentGreen = Color(0xFF06D6A0)
    val AccentMint = Color(0xFF38EF7D)
    val AccentError = Color(0xFFFF4E50)

    val TextPrimary = Color(0xFFFFFFFF)
    val TextSecondary = Color(0xFF94A3B8)
    val TextMuted = Color(0xFF64748B)
}

object AppGradients {
    val Brand = Brush.linearGradient(
        colors = listOf(Color(0xFF7928CA), Color(0xFFFF007F), Color(0xFFFF8A00)),
        start = Offset.Zero,
        end = Offset(Float.POSITIVE_INFINITY, Float.POSITIVE_INFINITY)
    )
    val CyanBlue = Brush.linearGradient(
        colors = listOf(Color(0xFF00F2FE), Color(0xFF4FACFE)),
        start = Offset.Zero,
        end = Offset(Float.POSITIVE_INFINITY, Float.POSITIVE_INFINITY)
    )
    val PurplePink = Brush.linearGradient(
        colors = listOf(Color(0xFF8A2BE2), Color(0xFFFF1493)),
        start = Offset.Zero,
        end = Offset(Float.POSITIVE_INFINITY, Float.POSITIVE_INFINITY)
    )
    val Gold = Brush.linearGradient(
        colors = listOf(Color(0xFFFFB703), Color(0xFFFB8500)),
        start = Offset.Zero,
        end = Offset(Float.POSITIVE_INFINITY, Float.POSITIVE_INFINITY)
    )
    val SharePurple = Brush.linearGradient(
        colors = listOf(Color(0xFFA855F7), Color(0xFF8B5CF6)),
        start = Offset.Zero,
        end = Offset(Float.POSITIVE_INFINITY, Float.POSITIVE_INFINITY)
    )
    val SavePurple = Brush.linearGradient(
        colors = listOf(Color(0xFF9333EA), Color(0xFF7C3AED)),
        start = Offset.Zero,
        end = Offset(Float.POSITIVE_INFINITY, Float.POSITIVE_INFINITY)
    )
}

object AppRadii {
    val Sm = RoundedCornerShape(8.dp)
    val Md = RoundedCornerShape(14.dp)
    val Lg = RoundedCornerShape(22.dp)
    val Xl = RoundedCornerShape(32.dp)
    val Pill = RoundedCornerShape(999.dp)
}

val OutfitFontFamily = FontFamily(
    Font(R.font.outfit, FontWeight.Normal),
    Font(R.font.outfit, FontWeight.SemiBold),
    Font(R.font.outfit, FontWeight.Bold),
    Font(R.font.outfit, FontWeight.ExtraBold)
)

val PlusJakartaFontFamily = FontFamily(
    Font(R.font.plus_jakarta_sans, FontWeight.Normal),
    Font(R.font.plus_jakarta_sans, FontWeight.Medium),
    Font(R.font.plus_jakarta_sans, FontWeight.SemiBold),
    Font(R.font.plus_jakarta_sans, FontWeight.Bold)
)

private val DarkColors = darkColorScheme(
    primary = AppColors.AccentCyan,
    secondary = AppColors.AccentPurple,
    tertiary = AppColors.AccentPink,
    background = AppColors.BgPrimary,
    surface = AppColors.BgSecondary,
    surfaceVariant = AppColors.BgTertiary,
    onPrimary = AppColors.BgPrimary,
    onSecondary = AppColors.TextPrimary,
    onBackground = AppColors.TextPrimary,
    onSurface = AppColors.TextPrimary,
    onSurfaceVariant = AppColors.TextSecondary
)

private val AppTypography = Typography().let { base ->
    base.copy(
        displayLarge = base.displayLarge.copy(fontFamily = OutfitFontFamily),
        displayMedium = base.displayMedium.copy(fontFamily = OutfitFontFamily),
        headlineLarge = base.headlineLarge.copy(fontFamily = OutfitFontFamily),
        headlineMedium = base.headlineMedium.copy(fontFamily = OutfitFontFamily),
        titleLarge = base.titleLarge.copy(fontFamily = OutfitFontFamily),
        titleMedium = base.titleMedium.copy(fontFamily = OutfitFontFamily),
        bodyLarge = base.bodyLarge.copy(fontFamily = PlusJakartaFontFamily),
        bodyMedium = base.bodyMedium.copy(fontFamily = PlusJakartaFontFamily),
        bodySmall = base.bodySmall.copy(fontFamily = PlusJakartaFontFamily),
        labelLarge = base.labelLarge.copy(fontFamily = PlusJakartaFontFamily),
        labelMedium = base.labelMedium.copy(fontFamily = PlusJakartaFontFamily),
        labelSmall = base.labelSmall.copy(fontFamily = PlusJakartaFontFamily)
    )
}

@Composable
fun CartoonifyTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = DarkColors,
        typography = AppTypography,
        content = content
    )
}

