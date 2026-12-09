package com.cartoonify.ui.screens

import android.graphics.Bitmap
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.Whatshot
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.cartoonify.data.PortraitSource
import com.cartoonify.data.SamplePortraits
import com.cartoonify.inference.ImageUtils
import com.cartoonify.ui.theme.AppColors
import com.cartoonify.ui.theme.AppGradients
import com.cartoonify.ui.theme.AppRadii
import com.cartoonify.ui.theme.OutfitFontFamily
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

private data class ShowcaseCardData(
    val tag: String,
    val title: String,
    val imageAsset: String,
    val portrait: PortraitSource,
    val styleId: String
)

@Composable
fun ExploreScreen(
    onOpenStudioWithPreset: (PortraitSource, String) -> Unit
) {
    val context = LocalContext.current

    val womanCroissant = remember { SamplePortraits.findById("woman_croissant")!!.toPortraitSource() }
    val girlSelfie = remember { SamplePortraits.findById("girl_selfie")!!.toPortraitSource() }
    val manSuit = remember { SamplePortraits.findById("man_suit")!!.toPortraitSource() }
    val couple = remember { SamplePortraits.findById("couple")!!.toPortraitSource() }
    val girlBench = remember {
        PortraitSource(
            id = "girl_bench",
            title = "Park Portrait",
            assetPath = "samples/girl_bench_real.jpg"
        )
    }

    val cards = remember {
        listOf(
            ShowcaseCardData("TRENDING", "Turn Photos to Anime", "samples/girl_selfie_anime.jpg", girlSelfie, "anime"),
            ShowcaseCardData("PARK ARTIST", "Cartoon Yourself", "samples/cartoon_yourself_girl.jpg", girlBench, "cartoon_avatar"),
            ShowcaseCardData("ACTION POSTER", "Game Poster Style", "samples/woman_cafe_cartoon.jpg", womanCroissant, "game_poster"),
            ShowcaseCardData("URBAN MURAL", "Street Art AI", "samples/man_suit_cartoon.jpg", manSuit, "street_art"),
            ShowcaseCardData("DISNEY 3D", "3D Pixar Avatar", "samples/couple_pixar3d.jpg", couple, "pixar3d"),
            ShowcaseCardData("BIG HEAD", "Caricature Artist", "samples/man_suit_cartoon.jpg", manSuit, "caricature")
        )
    }

    val bitmaps = remember { mutableStateOf<Map<String, Bitmap>>(emptyMap()) }
    LaunchedEffect(Unit) {
        val assets = (cards.map { it.imageAsset } + "samples/woman_cafe_cartoon.jpg").distinct()
        val loaded = withContext(Dispatchers.IO) {
            assets.associateWith { path ->
                ImageUtils.scaleToMaxDimension(
                    ImageUtils.decodeAssetBitmap(context, path),
                    520
                )
            }
        }
        bitmaps.value = loaded
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(bottom = 24.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        // Hero Banner: Riviera Rush Poster
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp, vertical = 6.dp)
                .height(220.dp)
                .clip(AppRadii.Lg)
                .border(1.dp, AppColors.BorderGlassBright, AppRadii.Lg)
                .clickable { onOpenStudioWithPreset(womanCroissant, "game_poster") }
        ) {
            bitmaps.value["samples/woman_cafe_cartoon.jpg"]?.let { bmp ->
                Image(
                    bitmap = bmp.asImageBitmap(),
                    contentDescription = "Game Poster Style Riviera Rush",
                    modifier = Modifier.fillMaxSize(),
                    contentScale = ContentScale.Crop
                )
            }
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(
                        Brush.verticalGradient(
                            listOf(Color.Transparent, Color(0xCC0A0C14))
                        )
                    )
            )
            Column(
                modifier = Modifier
                    .align(Alignment.BottomStart)
                    .padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(5.dp)
            ) {
                Row(
                    modifier = Modifier
                        .clip(AppRadii.Pill)
                        .background(AppGradients.Brand)
                        .padding(horizontal = 9.dp, vertical = 3.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.Whatshot,
                        contentDescription = null,
                        tint = Color.White,
                        modifier = Modifier.size(12.dp)
                    )
                    Text(
                        text = "FEATURED GAME POSTER",
                        color = Color.White,
                        fontSize = 10.sp,
                        fontWeight = FontWeight.ExtraBold
                    )
                }
                Text(
                    text = "Riviera Rush Poster",
                    fontFamily = OutfitFontFamily,
                    color = Color.White,
                    fontSize = 22.sp,
                    fontWeight = FontWeight.ExtraBold
                )
                Text(
                    text = "Grand Theft Auto & Riviera Rush comic game cover art with bold cel-shading",
                    color = AppColors.TextSecondary,
                    fontSize = 12.sp,
                    maxLines = 2
                )
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Text(
                        text = "Thử phong cách này ngay",
                        color = AppColors.AccentCyan,
                        fontSize = 13.sp,
                        fontWeight = FontWeight.Bold
                    )
                    Icon(
                        imageVector = Icons.AutoMirrored.Filled.ArrowForward,
                        contentDescription = null,
                        tint = AppColors.AccentCyan,
                        modifier = Modifier.size(16.dp)
                    )
                }
            }
        }

        // 100+ Styles Header
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = "100+ Phong cách Cartoon",
                    fontFamily = OutfitFontFamily,
                    color = Color.White,
                    fontSize = 18.sp,
                    fontWeight = FontWeight.ExtraBold
                )
                Text(
                    text = "Biến ảnh chân dung thành Anime, Caricature, Riviera Poster & 3D Pixar",
                    color = AppColors.TextSecondary,
                    fontSize = 12.sp
                )
            }
            Text(
                text = "100% CARTOON",
                color = AppColors.AccentCyan,
                fontSize = 11.sp,
                fontWeight = FontWeight.ExtraBold,
                modifier = Modifier
                    .clip(AppRadii.Pill)
                    .background(Color(0x1F00F2FE))
                    .padding(horizontal = 10.dp, vertical = 4.dp)
            )
        }

        // 2-column Showcase Grid
        Column(
            modifier = Modifier.padding(horizontal = 16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            cards.chunked(2).forEach { rowCards ->
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    rowCards.forEach { card ->
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .aspectRatio(0.76f)
                                .clip(AppRadii.Md)
                                .background(AppColors.BgSecondary)
                                .border(1.dp, AppColors.BorderGlass, AppRadii.Md)
                                .clickable { onOpenStudioWithPreset(card.portrait, card.styleId) }
                        ) {
                            bitmaps.value[card.imageAsset]?.let { bmp ->
                                Image(
                                    bitmap = bmp.asImageBitmap(),
                                    contentDescription = card.title,
                                    modifier = Modifier.fillMaxSize(),
                                    contentScale = ContentScale.Crop
                                )
                            }
                            Box(
                                modifier = Modifier
                                    .fillMaxSize()
                                    .background(
                                        Brush.verticalGradient(
                                            listOf(Color.Transparent, Color(0xD90A0C14))
                                        )
                                    )
                            )
                            Column(
                                modifier = Modifier
                                    .align(Alignment.BottomStart)
                                    .padding(10.dp),
                                verticalArrangement = Arrangement.spacedBy(2.dp)
                            ) {
                                Text(
                                    text = card.tag,
                                    color = AppColors.AccentCyan,
                                    fontSize = 10.sp,
                                    fontWeight = FontWeight.ExtraBold
                                )
                                Text(
                                    text = card.title,
                                    color = Color.White,
                                    fontSize = 13.sp,
                                    fontWeight = FontWeight.Bold
                                )
                            }
                        }
                    }
                    if (rowCards.size == 1) {
                        Spacer(Modifier.weight(1f))
                    }
                }
            }
        }
    }
}

