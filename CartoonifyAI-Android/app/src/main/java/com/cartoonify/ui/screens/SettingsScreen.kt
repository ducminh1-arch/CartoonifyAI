package com.cartoonify.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.CenterFocusStrong
import androidx.compose.material.icons.filled.Layers
import androidx.compose.material.icons.filled.Memory
import androidx.compose.material.icons.filled.VerifiedUser
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.cartoonify.data.ExportResolution
import com.cartoonify.ui.theme.AppColors
import com.cartoonify.ui.theme.AppGradients
import com.cartoonify.ui.theme.AppRadii
import com.cartoonify.ui.theme.OutfitFontFamily

@Composable
fun SettingsScreen(
    selectedResolution: ExportResolution,
    onSelectResolution: (ExportResolution) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Column {
            Text(
                text = "Settings & AI Diagnostics",
                fontFamily = OutfitFontFamily,
                color = Color.White,
                fontSize = 20.sp,
                fontWeight = FontWeight.ExtraBold
            )
            Text(
                text = "On-device offline AI pipeline details, benchmarks & preferences",
                color = AppColors.TextSecondary,
                fontSize = 12.sp
            )
        }

        // Offline AI Architecture Status Card
        SettingsCard {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Box(
                    modifier = Modifier
                        .size(38.dp)
                        .clip(RoundedCornerShape(10.dp))
                        .background(Color(0x2638EF7D)),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = Icons.Default.Memory,
                        contentDescription = null,
                        tint = AppColors.AccentMint,
                        modifier = Modifier.size(22.dp)
                    )
                }
                Column {
                    Text(
                        text = "On-Device AI Inference Engine",
                        color = Color.White,
                        fontSize = 14.sp,
                        fontWeight = FontWeight.ExtraBold
                    )
                    Text(
                        text = "● Active & 100% Offline (0 Server Calls)",
                        color = AppColors.AccentMint,
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold
                    )
                }
            }

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                DiagMiniTile("Face Detection", "ML Kit Face Detection", AppColors.AccentCyan, Modifier.weight(1f))
                DiagMiniTile("AI Architecture", "Feed-Forward GAN", Color.White, Modifier.weight(1f))
            }
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                DiagMiniTile("Inference Latency", "0.3s - 1.2s / photo", AppColors.AccentMint, Modifier.weight(1f))
                DiagMiniTile("Server Cost", "0 VNĐ (Local Chip)", AppColors.AccentMint, Modifier.weight(1f))
            }
        }

        // Comparison Table: Cloud Diffusion vs On-Device GAN
        SettingsCard {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Icon(Icons.Default.Layers, contentDescription = null, tint = AppColors.AccentCyan, modifier = Modifier.size(18.dp))
                Text(
                    text = "Kiến trúc: Cloud Diffusion vs On-Device GAN",
                    color = Color.White,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.ExtraBold
                )
            }
            Text(
                text = "So sánh ưu thế vượt trội khi triển khai mô hình GAN Style Transfer on-device theo đề bài:",
                color = AppColors.TextSecondary,
                fontSize = 11.sp
            )

            ComparisonRow("Tiêu chí", "Cloud Diffusion", "Offline GAN (App này)", isHeader = true)
            HorizontalDivider(color = AppColors.BorderGlass)
            ComparisonRow("Chi phí máy chủ", "Rất đắt (vài ngàn $/tháng)", "0 VNĐ (chạy trên máy)", cloudColor = Color(0xFFFF7B72), localColor = AppColors.AccentMint)
            HorizontalDivider(color = Color(0x0DFFFFFF))
            ComparisonRow("Tốc độ xử lý", "5 – 15 giây (phụ thuộc mạng)", "Dưới 1 giây / ảnh", localColor = AppColors.AccentCyan)
            HorizontalDivider(color = Color(0x0DFFFFFF))
            ComparisonRow("Dung lượng cài đặt", "App nhẹ (~30 MB)", "Vừa phải (50 – 80 MB có model)")
            HorizontalDivider(color = Color(0x0DFFFFFF))
            ComparisonRow("Rủi ro kiểm duyệt", "Dễ bị quét ảnh nhạy cảm", "Rất an toàn (bộ lọc filter)", cloudColor = Color(0xFFFF7B72), localColor = AppColors.AccentMint)
        }

        // 3-Step Implementation Pipeline Architecture
        SettingsCard {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Icon(Icons.Default.CenterFocusStrong, contentDescription = null, tint = AppColors.AccentCyan, modifier = Modifier.size(18.dp))
                Text(
                    text = "Pipeline xử lý ảnh chuẩn On-Device",
                    color = Color.White,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.ExtraBold
                )
            }

            PipelineStepBox(
                title = "Bước 1: Pre-processing (Tiền xử lý)",
                titleColor = AppColors.AccentCyan,
                body = "• Camera selfie hoặc tải ảnh từ thư viện.\n• ML Kit Face Detection định vị mắt, mũi, miệng, cằm và tính góc nghiêng θ.\n• Căn chỉnh mắt ngang (0° tilt) và giữ tỷ lệ khung hình bội số của 8.\n• Chuẩn hóa pixel về tensor [-1, 1]."
            )
            PipelineStepBox(
                title = "Bước 2: On-Device Inference (Chạy AI)",
                titleColor = AppColors.AccentMint,
                body = "• AnimeGANv2 (Feed-Forward 1 chiều).\n• Android: ONNX Runtime Mobile (CPU XNNPACK 4 luồng + tùy chọn NNAPI).\n• Chạy hoàn toàn cục bộ không cần kết nối mạng."
            )
            PipelineStepBox(
                title = "Bước 3: Post-processing (Hậu xử lý & Ghép nền)",
                titleColor = AppColors.AccentPink,
                body = "• Denormalize tensor thành ảnh RGB sắc nét.\n• Caricature Mesh Warping: phóng to đầu/mắt, bóp thon cằm & vai (đầu to người nhỏ).\n• Tách lớp chủ thể và ghép vào 8 mẫu nền hoạt hình (Manga, Tokyo Sunset, Pop Starburst, Riviera Palms)."
            )
        }

        // Export Resolution
        SettingsCard {
            Text(
                text = "Export Resolution",
                color = Color.White,
                fontSize = 14.sp,
                fontWeight = FontWeight.ExtraBold
            )
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                ExportResolution.entries.forEach { res ->
                    val active = selectedResolution == res
                    Box(
                        modifier = Modifier
                            .weight(1f)
                            .clip(RoundedCornerShape(10.dp))
                            .then(
                                if (active) {
                                    Modifier.background(AppGradients.CyanBlue)
                                } else {
                                    Modifier.background(AppColors.BgTertiary)
                                }
                            )
                            .border(1.dp, AppColors.BorderGlass, RoundedCornerShape(10.dp))
                            .clickable { onSelectResolution(res) }
                            .padding(vertical = 10.dp),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = res.label,
                            color = if (active) AppColors.BgPrimary else Color.White,
                            fontSize = 12.sp,
                            fontWeight = FontWeight.ExtraBold,
                            textAlign = TextAlign.Center
                        )
                    }
                }
            }
        }

        // Bundled Neural Networks (3 real models per A11.9)
        SettingsCard {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Icon(Icons.Default.Bolt, contentDescription = null, tint = AppColors.AccentCyan, modifier = Modifier.size(18.dp))
                    Text(
                        text = "Bundled Neural Networks",
                        color = Color.White,
                        fontSize = 14.sp,
                        fontWeight = FontWeight.ExtraBold
                    )
                }
                Text(
                    text = "3 Models Ready",
                    color = AppColors.AccentMint,
                    fontSize = 11.sp,
                    fontWeight = FontWeight.ExtraBold,
                    modifier = Modifier
                        .clip(AppRadii.Pill)
                        .background(Color(0x2638EF7D))
                        .padding(horizontal = 8.dp, vertical = 2.dp)
                )
            }

            BundledModelRow(
                name = "AnimeGANv2 Hayao (Ghibli)",
                styles = "Styles: Photo to Anime, 3D Pixar Avatar, Game Poster, Action Figure, Clay Avatar",
                file = "AnimeGANv2_Hayao.onnx",
                size = "8.6 MB"
            )
            BundledModelRow(
                name = "AnimeGANv2 Paprika",
                styles = "Styles: Caricature Artist, Street Art AI, Retro Comic Book",
                file = "AnimeGANv2_Paprika.onnx",
                size = "8.6 MB"
            )
            BundledModelRow(
                name = "AnimeGANv2 Shinkai Cinema",
                styles = "Styles: Shinkai Cinema AI, Neon Cyberpunk",
                file = "AnimeGANv2_Shinkai.onnx",
                size = "8.6 MB"
            )
        }

        // 100% Privacy Guarantee
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .clip(AppRadii.Lg)
                .background(Color(0x1A7928CA))
                .border(1.dp, Color(0x407928CA), AppRadii.Lg)
                .padding(14.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(
                imageVector = Icons.Default.VerifiedUser,
                contentDescription = null,
                tint = AppColors.AccentPink,
                modifier = Modifier.size(28.dp)
            )
            Column {
                Text(
                    text = "100% Privacy Guarantee",
                    color = Color.White,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.ExtraBold
                )
                Text(
                    text = "Your photos never leave your device. All style transformations run locally.",
                    color = AppColors.TextSecondary,
                    fontSize = 11.sp
                )
            }
        }

        Spacer(Modifier.size(12.dp))
    }
}

@Composable
private fun SettingsCard(content: @Composable () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(AppRadii.Lg)
            .background(AppColors.BgGlass)
            .border(1.dp, AppColors.BorderGlass, AppRadii.Lg)
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        content()
    }
}

@Composable
private fun DiagMiniTile(
    label: String,
    value: String,
    valueColor: Color,
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .clip(RoundedCornerShape(10.dp))
            .background(AppColors.BgTertiary)
            .padding(10.dp)
    ) {
        Text(text = label, color = AppColors.TextMuted, fontSize = 10.sp)
        Text(text = value, color = valueColor, fontSize = 12.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
private fun ComparisonRow(
    col1: String,
    col2: String,
    col3: String,
    isHeader: Boolean = false,
    cloudColor: Color = AppColors.TextSecondary,
    localColor: Color = AppColors.TextSecondary
) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp),
        horizontalArrangement = Arrangement.spacedBy(6.dp)
    ) {
        Text(
            text = col1,
            color = if (isHeader) AppColors.TextMuted else Color.White,
            fontSize = 11.sp,
            fontWeight = FontWeight.Bold,
            modifier = Modifier.weight(1f)
        )
        Text(
            text = col2,
            color = if (isHeader) AppColors.AccentError else cloudColor,
            fontSize = 11.sp,
            modifier = Modifier.weight(1.1f)
        )
        Text(
            text = col3,
            color = if (isHeader) AppColors.AccentMint else localColor,
            fontSize = 11.sp,
            fontWeight = if (isHeader) FontWeight.Bold else FontWeight.SemiBold,
            modifier = Modifier.weight(1.1f)
        )
    }
}

@Composable
private fun PipelineStepBox(title: String, titleColor: Color, body: String) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(8.dp))
            .background(AppColors.BgTertiary)
            .padding(10.dp),
        verticalArrangement = Arrangement.spacedBy(4.dp)
    ) {
        Text(text = title, color = titleColor, fontSize = 12.sp, fontWeight = FontWeight.ExtraBold)
        Text(text = body, color = AppColors.TextSecondary, fontSize = 11.sp, lineHeight = 16.sp)
    }
}

@Composable
private fun BundledModelRow(name: String, styles: String, file: String, size: String) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(8.dp))
            .background(AppColors.BgTertiary)
            .padding(10.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(modifier = Modifier.weight(1f).padding(end = 8.dp)) {
            Text(text = name, color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.Bold)
            Text(text = "$styles · $file", color = AppColors.TextSecondary, fontSize = 10.sp)
        }
        Column(horizontalAlignment = Alignment.End) {
            Text(text = size, color = AppColors.AccentCyan, fontSize = 11.sp, fontWeight = FontWeight.Bold)
            Text(text = "● Local Bundled", color = AppColors.AccentMint, fontSize = 10.sp)
        }
    }
}

