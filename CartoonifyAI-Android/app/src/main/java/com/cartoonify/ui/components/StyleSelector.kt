package com.cartoonify.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.Category
import androidx.compose.material.icons.filled.Inventory2
import androidx.compose.material.icons.filled.MenuBook
import androidx.compose.material.icons.filled.Palette
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.SentimentVerySatisfied
import androidx.compose.material.icons.filled.SportsEsports
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.cartoonify.core.CartoonStyle
import com.cartoonify.core.Styles
import com.cartoonify.ui.theme.AppColors
import com.cartoonify.ui.theme.AppRadii

@Composable
fun StyleSelector(
    currentStyleId: String?,
    onSelectStyle: (CartoonStyle) -> Unit
) {
    var activeCategory by remember { mutableStateOf("All") }
    val filteredStyles = remember(activeCategory) {
        Styles.filterByCategory(activeCategory)
    }

    Column(modifier = Modifier.fillMaxWidth().padding(vertical = 6.dp)) {
        // Category Pills
        LazyRow(
            contentPadding = PaddingValues(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            items(Styles.CATEGORIES) { cat ->
                val active = activeCategory == cat
                Box(
                    modifier = Modifier
                        .clip(AppRadii.Pill)
                        .background(if (active) AppColors.AccentCyan else AppColors.BgGlass)
                        .border(
                            1.dp,
                            if (active) AppColors.AccentCyan else AppColors.BorderGlass,
                            AppRadii.Pill
                        )
                        .clickable { activeCategory = cat }
                        .padding(horizontal = 14.dp, vertical = 7.dp)
                ) {
                    Text(
                        text = cat,
                        color = if (active) AppColors.BgPrimary else AppColors.TextSecondary,
                        fontSize = 12.sp,
                        fontWeight = if (active) FontWeight.ExtraBold else FontWeight.SemiBold
                    )
                }
            }
        }

        Spacer(Modifier.height(10.dp))

        // Styles Horizontal Carousel
        LazyRow(
            contentPadding = PaddingValues(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            items(filteredStyles, key = { it.id }) { style ->
                val isActive = currentStyleId == style.id
                Box(
                    modifier = Modifier
                        .width(96.dp)
                        .clip(AppRadii.Md)
                        .background(if (isActive) Color(0x1F00F2FE) else AppColors.BgGlass)
                        .border(
                            width = if (isActive) 2.dp else 1.dp,
                            color = if (isActive) AppColors.AccentCyan else AppColors.BorderGlass,
                            shape = AppRadii.Md
                        )
                        .clickable { onSelectStyle(style) }
                        .padding(horizontal = 8.dp, vertical = 10.dp)
                ) {
                    Column(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        Box(
                            modifier = Modifier
                                .size(48.dp)
                                .clip(CircleShape)
                                .background(
                                    Brush.linearGradient(
                                        listOf(
                                            Color(style.gradientStartHex),
                                            Color(style.gradientEndHex)
                                        )
                                    )
                                ),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = styleIcon(style.iconName),
                                contentDescription = style.name,
                                tint = Color.White,
                                modifier = Modifier.size(22.dp)
                            )
                        }
                        Spacer(Modifier.height(8.dp))
                        Text(
                            text = style.name,
                            color = if (isActive) Color.White else AppColors.TextSecondary,
                            fontSize = 11.sp,
                            fontWeight = if (isActive) FontWeight.Bold else FontWeight.Medium,
                            maxLines = 2,
                            overflow = TextOverflow.Ellipsis,
                            textAlign = TextAlign.Center,
                            lineHeight = 13.sp
                        )
                    }

                    if (style.tag.isNotBlank()) {
                        Text(
                            text = style.tag,
                            color = Color.White,
                            fontSize = 9.sp,
                            fontWeight = FontWeight.Bold,
                            modifier = Modifier
                                .align(Alignment.TopStart)
                                .clip(RoundedCornerShape(4.dp))
                                .background(Color(0xB30A0C14))
                                .padding(horizontal = 4.dp, vertical = 1.dp)
                        )
                    }

                    if (style.usesAi) {
                        Text(
                            text = "🧠 AI",
                            color = Color.White,
                            fontSize = 9.sp,
                            fontWeight = FontWeight.ExtraBold,
                            modifier = Modifier
                                .align(Alignment.TopEnd)
                                .clip(RoundedCornerShape(4.dp))
                                .background(
                                    Brush.linearGradient(
                                        listOf(Color(0xFF00B4D8), Color(0xFF0077B6))
                                    )
                                )
                                .padding(horizontal = 4.dp, vertical = 1.dp)
                        )
                    }
                }
            }
        }
    }
}

private fun styleIcon(name: String): ImageVector = when (name) {
    "Smile" -> Icons.Default.SentimentVerySatisfied
    "User" -> Icons.Default.Person
    "Gamepad2" -> Icons.Default.SportsEsports
    "Palette" -> Icons.Default.Palette
    "Box" -> Icons.Default.Inventory2
    "BookOpen" -> Icons.Default.MenuBook
    "Zap" -> Icons.Default.Bolt
    "Shapes" -> Icons.Default.Category
    else -> Icons.Default.AutoAwesome
}

