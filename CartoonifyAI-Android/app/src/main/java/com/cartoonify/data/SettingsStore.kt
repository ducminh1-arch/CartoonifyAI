package com.cartoonify.data

import android.content.Context

enum class ExportResolution(val label: String, val maxDimension: Int) {
    HD_720("720p", 720),
    FHD_1080("1080p", 1080),
    UHD_2K("2K Ultra", 1440);

    companion object {
        fun fromLabel(label: String): ExportResolution =
            entries.firstOrNull { it.label == label } ?: FHD_1080
    }
}

class SettingsStore(context: Context) {
    private val prefs = context.getSharedPreferences("cartoonify_settings", Context.MODE_PRIVATE)

    fun getExportResolution(): ExportResolution {
        val saved = prefs.getString(KEY_EXPORT_RES, ExportResolution.FHD_1080.label)
            ?: ExportResolution.FHD_1080.label
        return ExportResolution.fromLabel(saved)
    }

    fun setExportResolution(resolution: ExportResolution) {
        prefs.edit().putString(KEY_EXPORT_RES, resolution.label).apply()
    }

    companion object {
        private const val KEY_EXPORT_RES = "export_resolution"
    }
}

