package com.cartoonify.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoFixHigh
import androidx.compose.material.icons.filled.Explore
import androidx.compose.material.icons.filled.Image
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.cartoonify.ai.R
import com.cartoonify.ui.AppTab
import com.cartoonify.ui.theme.AppColors

@Composable
fun AppBottomNav(
    currentTab: AppTab,
    onTabChange: (AppTab) -> Unit
) {
    data class NavEntry(val tab: AppTab, val label: String, val icon: ImageVector)
    val tabs = listOf(
        NavEntry(AppTab.Explore, stringResource(R.string.nav_explore), Icons.Default.Explore),
        NavEntry(AppTab.Studio, stringResource(R.string.nav_studio), Icons.Default.AutoFixHigh),
        NavEntry(AppTab.Creations, stringResource(R.string.nav_creations), Icons.Default.Image),
        NavEntry(AppTab.Settings, stringResource(R.string.nav_settings), Icons.Default.Settings)
    )

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(AppColors.BgGlassHeavy)
            .border(1.dp, AppColors.BorderGlass)
            .navigationBarsPadding()
            .padding(vertical = 8.dp, horizontal = 8.dp),
        horizontalArrangement = Arrangement.SpaceAround,
        verticalAlignment = Alignment.CenterVertically
    ) {
        tabs.forEach { entry ->
            val isActive = currentTab == entry.tab
            val tint = if (isActive) AppColors.AccentCyan else AppColors.TextSecondary
            Column(
                modifier = Modifier
                    .weight(1f)
                    .clickable { onTabChange(entry.tab) }
                    .padding(vertical = 4.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Icon(
                    imageVector = entry.icon,
                    contentDescription = entry.label,
                    tint = tint,
                    modifier = Modifier.size(22.dp)
                )
                Spacer(Modifier.height(3.dp))
                Text(
                    text = entry.label,
                    color = tint,
                    fontSize = 11.sp,
                    fontWeight = if (isActive) FontWeight.Bold else FontWeight.Medium
                )
                Spacer(Modifier.height(3.dp))
                if (isActive) {
                    Box(
                        modifier = Modifier
                            .size(5.dp)
                            .clip(CircleShape)
                            .background(AppColors.AccentCyan)
                    )
                } else {
                    Spacer(Modifier.height(5.dp))
                }
            }
        }
    }
}

