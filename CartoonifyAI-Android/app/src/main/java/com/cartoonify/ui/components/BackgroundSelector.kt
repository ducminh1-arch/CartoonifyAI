package com.cartoonify.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Image
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.cartoonify.ai.R
import com.cartoonify.draw.BackgroundTemplates
import com.cartoonify.ui.theme.AppColors

@Composable
fun BackgroundSelector(
    currentTemplateId: String,
    onSelectTemplate: (String) -> Unit
) {
    val activeName = BackgroundTemplates.ALL.firstOrNull { it.id == currentTemplateId }?.name ?: "Default"

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 6.dp)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                Icon(
                    imageVector = Icons.Default.Image,
                    contentDescription = null,
                    tint = AppColors.AccentMint,
                    modifier = Modifier.size(14.dp)
                )
                Text(
                    text = stringResource(R.string.section_backgrounds),
                    color = AppColors.TextMuted,
                    fontSize = 11.sp,
                    fontWeight = FontWeight.ExtraBold
                )
            }
            Text(
                text = activeName,
                color = AppColors.AccentMint,
                fontSize = 11.sp,
                fontWeight = FontWeight.Bold
            )
        }

        Spacer(Modifier.height(6.dp))

        LazyRow(
            contentPadding = PaddingValues(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            items(BackgroundTemplates.ALL, key = { it.id }) { tmpl ->
                val isActive = currentTemplateId == tmpl.id
                Column(
                    modifier = Modifier
                        .width(86.dp)
                        .clip(RoundedCornerShape(10.dp))
                        .background(if (isActive) Color(0x1F38EF7D) else AppColors.BgGlass)
                        .border(
                            width = if (isActive) 2.dp else 1.dp,
                            color = if (isActive) AppColors.AccentMint else AppColors.BorderGlass,
                            shape = RoundedCornerShape(10.dp)
                        )
                        .clickable { onSelectTemplate(tmpl.id) }
                        .padding(5.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    val swatchModifier = Modifier
                        .fillMaxWidth()
                        .height(42.dp)
                        .clip(RoundedCornerShape(6.dp))
                        .border(1.dp, Color(0x1AFFFFFF), RoundedCornerShape(6.dp))
                    val swatchBg = if (tmpl.previewColors.size >= 2) {
                        swatchModifier.background(
                            Brush.linearGradient(tmpl.previewColors.map { Color(it) })
                        )
                    } else {
                        swatchModifier.background(Color(tmpl.previewColors.first()))
                    }

                    Box(modifier = swatchBg, contentAlignment = Alignment.Center) {
                        Text(
                            text = if (tmpl.id == "none") "Clean" else tmpl.category,
                            color = if (tmpl.id == "comic_halftone") Color(0xFF1E2230) else Color.White,
                            fontSize = 10.sp,
                            fontWeight = FontWeight.ExtraBold
                        )
                    }
                    Text(
                        text = tmpl.name,
                        color = if (isActive) Color.White else AppColors.TextSecondary,
                        fontSize = 10.sp,
                        fontWeight = if (isActive) FontWeight.ExtraBold else FontWeight.SemiBold,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        textAlign = TextAlign.Center,
                        modifier = Modifier.fillMaxWidth()
                    )
                }
            }
        }
    }
}

