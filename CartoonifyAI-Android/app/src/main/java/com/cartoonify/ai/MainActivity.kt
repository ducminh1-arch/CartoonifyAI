package com.cartoonify.ai

import android.content.ComponentCallbacks2
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material3.Icon
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.cartoonify.camera.CameraSheet
import com.cartoonify.ui.AppTab
import com.cartoonify.ui.StudioViewModel
import com.cartoonify.ui.components.AppBottomNav
import com.cartoonify.ui.components.AppHeader
import com.cartoonify.ui.components.ConfettiOverlay
import com.cartoonify.ui.components.ProModal
import com.cartoonify.ui.screens.CreationsScreen
import com.cartoonify.ui.screens.ExploreScreen
import com.cartoonify.ui.screens.SettingsScreen
import com.cartoonify.ui.screens.StudioScreen
import com.cartoonify.ui.theme.AppColors
import com.cartoonify.ui.theme.AppRadii
import com.cartoonify.ui.theme.CartoonifyTheme

class MainActivity : ComponentActivity() {

    private val viewModel: StudioViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()

        setContent {
            CartoonifyTheme {
                CartoonifyAppRoot(viewModel = viewModel)
            }
        }
    }

    override fun onTrimMemory(level: Int) {
        super.onTrimMemory(level)
        if (level >= ComponentCallbacks2.TRIM_MEMORY_BACKGROUND) {
            viewModel.onnxEngine.releaseSessions()
        }
    }
}

@Composable
private fun CartoonifyAppRoot(viewModel: StudioViewModel) {
    val state by viewModel.uiState.collectAsState()

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(AppColors.BgPrimary)
    ) {
        Scaffold(
            containerColor = AppColors.BgPrimary,
            topBar = {
                AppHeader(onOpenProModal = { viewModel.setProModalOpen(true) })
            },
            bottomBar = {
                AppBottomNav(
                    currentTab = state.activeTab,
                    onTabChange = { viewModel.setActiveTab(it) }
                )
            }
        ) { innerPadding ->
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(innerPadding)
            ) {
                when (state.activeTab) {
                    AppTab.Studio -> StudioScreen(state = state, viewModel = viewModel)
                    AppTab.Explore -> ExploreScreen(
                        onOpenStudioWithPreset = { portrait, styleId ->
                            viewModel.openStudioWithPreset(portrait, styleId)
                        }
                    )
                    AppTab.Creations -> CreationsScreen(
                        creations = state.creations,
                        onDownloadCreation = { viewModel.downloadCreation(it) },
                        onDeleteCreation = { viewModel.deleteCreation(it) },
                        onEditCreation = { viewModel.editCreationInStudio(it) }
                    )
                    AppTab.Settings -> SettingsScreen(
                        selectedResolution = state.exportResolution,
                        onSelectResolution = { viewModel.setExportResolution(it) }
                    )
                }
            }
        }

        // Toast Banner
        state.toastMessage?.let { msg ->
            Row(
                modifier = Modifier
                    .align(Alignment.TopCenter)
                    .padding(top = 84.dp, start = 20.dp, end = 20.dp)
                    .clip(AppRadii.Pill)
                    .background(AppColors.BgGlassHeavy)
                    .border(1.dp, Color(0x4D00F2FE), AppRadii.Pill)
                    .padding(horizontal = 16.dp, vertical = 10.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Icon(
                    imageVector = Icons.Default.CheckCircle,
                    contentDescription = null,
                    tint = AppColors.AccentCyan,
                    modifier = Modifier.size(16.dp)
                )
                Text(
                    text = msg,
                    color = Color.White,
                    fontSize = 13.sp,
                    fontWeight = FontWeight.SemiBold
                )
            }
        }

        // Confetti burst on Save
        ConfettiOverlay(triggerKey = state.confettiKey)

        // CameraX Modal Sheet
        if (state.isCameraOpen) {
            CameraSheet(
                onClose = { viewModel.setCameraOpen(false) },
                onCapture = { bmp -> viewModel.onPhotoCaptured(bmp) }
            )
        }

        // PRO Modal
        if (state.isProModalOpen) {
            ProModal(onClose = { viewModel.setProModalOpen(false) })
        }
    }
}
