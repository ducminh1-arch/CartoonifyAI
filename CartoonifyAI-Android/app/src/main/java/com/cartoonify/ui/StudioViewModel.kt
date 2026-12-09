package com.cartoonify.ui

import android.app.Application
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.cartoonify.ai.R
import com.cartoonify.core.CartoonStyle
import com.cartoonify.core.FaceLandmarks
import com.cartoonify.core.Styles
import com.cartoonify.core.TuningParams
import com.cartoonify.data.CreationItem
import com.cartoonify.data.CreationsRepository
import com.cartoonify.data.ExportResolution
import com.cartoonify.data.MediaHelper
import com.cartoonify.data.PortraitSource
import com.cartoonify.data.SamplePortraits
import com.cartoonify.data.SettingsStore
import com.cartoonify.face.FaceDetectorEngine
import com.cartoonify.inference.CartoonProcessor
import com.cartoonify.inference.CartoonifyDiagnostics
import com.cartoonify.inference.CartoonifyOptions
import com.cartoonify.inference.ImageUtils
import com.cartoonify.inference.OnnxInferenceEngine
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File

enum class AppTab {
    Explore, Studio, Creations, Settings
}

enum class StudioViewMode {
    Split, Cartoon, Pip
}

data class StudioUiState(
    val activeTab: AppTab = AppTab.Studio,
    val selectedPortrait: PortraitSource = SamplePortraits.ALL.first().toPortraitSource(),
    val originalBitmap: Bitmap? = null,
    val processedBitmap: Bitmap? = null,
    val workingSourceBitmap: Bitmap? = null,
    val currentStyleId: String? = null,
    val isTransformed: Boolean = false,
    val viewMode: StudioViewMode = StudioViewMode.Split,
    val backgroundTemplate: String = "none",
    val tuningParams: TuningParams = TuningParams(),
    val showTuning: Boolean = false,
    val isProcessing: Boolean = false,
    val progressMessage: String = "",
    val progressPercent: Int = 0,
    val landmarks: FaceLandmarks? = null,
    val diagnostics: CartoonifyDiagnostics? = null,
    val toastMessage: String? = null,
    val confettiKey: Int = 0,
    val isCameraOpen: Boolean = false,
    val isProModalOpen: Boolean = false,
    val exportResolution: ExportResolution = ExportResolution.FHD_1080,
    val maxDimension: Int = 1080,
    val creations: List<CreationItem> = emptyList()
)

class StudioViewModel(application: Application) : AndroidViewModel(application) {

    private val appContext = application.applicationContext
    val onnxEngine = OnnxInferenceEngine(appContext)
    private val faceDetector = FaceDetectorEngine()
    private val processor = CartoonProcessor(onnxEngine, faceDetector)
    private val creationsRepo = CreationsRepository(appContext)
    private val settingsStore = SettingsStore(appContext)

    private val _uiState = MutableStateFlow(
        settingsStore.getExportResolution().let { res ->
            StudioUiState(exportResolution = res, maxDimension = res.maxDimension)
        }
    )
    val uiState: StateFlow<StudioUiState> = _uiState.asStateFlow()

    private var toastJob: Job? = null
    private var debounceJob: Job? = null
    private var processJob: Job? = null

    init {
        loadPortraitBitmap(_uiState.value.selectedPortrait)
        viewModelScope.launch {
            val saved = creationsRepo.loadAll()
            _uiState.update { it.copy(creations = saved) }
        }
    }

    fun setActiveTab(tab: AppTab) {
        _uiState.update { it.copy(activeTab = tab) }
    }

    fun setProModalOpen(open: Boolean) {
        _uiState.update { it.copy(isProModalOpen = open) }
    }

    fun setCameraOpen(open: Boolean) {
        _uiState.update { it.copy(isCameraOpen = open) }
    }

    fun setViewMode(mode: StudioViewMode) {
        _uiState.update { it.copy(viewMode = mode) }
    }

    fun toggleShowTuning() {
        _uiState.update { it.copy(showTuning = !it.showTuning) }
    }

    fun showToast(message: String) {
        toastJob?.cancel()
        _uiState.update { it.copy(toastMessage = message) }
        toastJob = viewModelScope.launch {
            delay(3000)
            _uiState.update { it.copy(toastMessage = null) }
        }
    }

    fun selectPortrait(portrait: PortraitSource, autoStyleId: String? = null) {
        debounceJob?.cancel()
        processJob?.cancel()
        _uiState.update {
            it.copy(
                selectedPortrait = portrait,
                isTransformed = false,
                processedBitmap = null,
                workingSourceBitmap = null,
                currentStyleId = null,
                landmarks = null,
                diagnostics = null
            )
        }
        viewModelScope.launch {
            val bmp = decodePortrait(portrait)
            _uiState.update { it.copy(originalBitmap = bmp) }
            if (autoStyleId != null && bmp != null) {
                Styles.findById(autoStyleId)?.let { selectStyle(it) }
            }
        }
    }

    fun onPhotoUploaded(uri: Uri) {
        viewModelScope.launch {
            val bmp = withContext(Dispatchers.IO) {
                ImageUtils.decodeUriWithExif(appContext, uri)
            }
            val file = File(appContext.cacheDir, "upload_${System.currentTimeMillis()}.jpg")
            withContext(Dispatchers.IO) {
                file.outputStream().use { bmp.compress(Bitmap.CompressFormat.JPEG, 95, it) }
            }
            val source = PortraitSource(
                id = "custom_${System.currentTimeMillis()}",
                title = "Ảnh tải lên của bạn",
                filePath = file.absolutePath
            )
            debounceJob?.cancel()
            processJob?.cancel()
            _uiState.update {
                it.copy(
                    selectedPortrait = source,
                    originalBitmap = bmp,
                    isTransformed = false,
                    processedBitmap = null,
                    workingSourceBitmap = null,
                    currentStyleId = null,
                    landmarks = null,
                    diagnostics = null
                )
            }
            showToast(appContext.getString(R.string.toast_uploaded))
        }
    }

    fun onPhotoCaptured(bitmap: Bitmap) {
        viewModelScope.launch {
            val file = File(appContext.cacheDir, "selfie_${System.currentTimeMillis()}.jpg")
            withContext(Dispatchers.IO) {
                file.outputStream().use { bitmap.compress(Bitmap.CompressFormat.JPEG, 95, it) }
            }
            val source = PortraitSource(
                id = "selfie_${System.currentTimeMillis()}",
                title = "Ảnh chụp Selfie",
                filePath = file.absolutePath
            )
            debounceJob?.cancel()
            processJob?.cancel()
            _uiState.update {
                it.copy(
                    selectedPortrait = source,
                    originalBitmap = bitmap,
                    isTransformed = false,
                    processedBitmap = null,
                    workingSourceBitmap = null,
                    currentStyleId = null,
                    landmarks = null,
                    diagnostics = null,
                    isCameraOpen = false
                )
            }
            showToast(appContext.getString(R.string.toast_captured))
        }
    }

    fun selectStyle(style: CartoonStyle) {
        val current = _uiState.value
        val updatedParams = current.tuningParams.withStyle(style)
        _uiState.update {
            it.copy(
                currentStyleId = style.id,
                tuningParams = updatedParams
            )
        }

        val sample = SamplePortraits.findById(current.selectedPortrait.id)
        if (sample != null) {
            val preRendered = sample.styleArtworks[style.id]
            if (preRendered != null) {
                viewModelScope.launch {
                    val bmp = withContext(Dispatchers.IO) {
                        ImageUtils.decodeAssetBitmap(appContext, preRendered)
                    }
                    _uiState.update {
                        it.copy(
                            processedBitmap = bmp,
                            isTransformed = true,
                            isProcessing = false
                        )
                    }
                    showToast("✨ Switched to ${style.name}!")
                }
                return
            }

            // Sample without dedicated pre-rendered artwork: run pipeline on sample.resultUrl
            viewModelScope.launch {
                val baseCartoon = withContext(Dispatchers.IO) {
                    ImageUtils.decodeAssetBitmap(appContext, sample.resultUrl)
                }
                _uiState.update { it.copy(isTransformed = true) }
                runPipeline(baseCartoon, style.id, updatedParams, current.backgroundTemplate) {
                    showToast("✨ Applied ${style.name}!")
                }
            }
            return
        }

        val orig = current.originalBitmap ?: return
        _uiState.update { it.copy(isTransformed = true) }
        runPipeline(orig, style.id, updatedParams, current.backgroundTemplate) {
            showToast("✨ Switched to ${style.name}!")
        }
    }

    fun selectBackground(templateId: String) {
        val current = _uiState.value
        _uiState.update { it.copy(backgroundTemplate = templateId) }
        val styleId = current.currentStyleId ?: return
        val sample = SamplePortraits.findById(current.selectedPortrait.id)
        if (sample != null) {
            viewModelScope.launch {
                val src = withContext(Dispatchers.IO) {
                    ImageUtils.decodeAssetBitmap(appContext, sample.resultUrl)
                }
                runPipeline(src, styleId, current.tuningParams, templateId)
            }
        } else {
            val orig = current.originalBitmap ?: return
            runPipeline(orig, styleId, current.tuningParams, templateId)
        }
    }

    fun updateTuningParam(transform: (TuningParams) -> TuningParams) {
        val current = _uiState.value
        val updated = transform(current.tuningParams)
        val landmarkToggleOnly = updated.showLandmarks != current.tuningParams.showLandmarks &&
            updated.copy(showLandmarks = current.tuningParams.showLandmarks) == current.tuningParams
        _uiState.update { it.copy(tuningParams = updated) }

        if (landmarkToggleOnly) return
        if (!current.isTransformed) return
        if (SamplePortraits.findById(current.selectedPortrait.id) != null) return

        val styleId = current.currentStyleId ?: return
        val orig = current.originalBitmap ?: return

        debounceJob?.cancel()
        debounceJob = viewModelScope.launch {
            delay(300)
            if (!_uiState.value.isProcessing) {
                runPipeline(orig, styleId, _uiState.value.tuningParams, _uiState.value.backgroundTemplate)
            }
        }
    }

    fun resetTuningParams() {
        val defaults = TuningParams()
        _uiState.update { it.copy(tuningParams = defaults) }
        val current = _uiState.value
        if (current.isTransformed && SamplePortraits.findById(current.selectedPortrait.id) == null) {
            val styleId = current.currentStyleId ?: return
            val orig = current.originalBitmap ?: return
            debounceJob?.cancel()
            runPipeline(orig, styleId, defaults, current.backgroundTemplate)
        }
    }

    fun revertToOriginal() {
        _uiState.update { it.copy(isTransformed = false) }
        showToast(appContext.getString(R.string.toast_reverted))
    }

    fun saveToLibrary() {
        val current = _uiState.value
        val resultBmp = if (current.isTransformed && current.processedBitmap != null) {
            current.processedBitmap
        } else {
            current.originalBitmap
        } ?: return
        val origBmp = current.originalBitmap ?: resultBmp
        val styleId = current.currentStyleId ?: "original"

        viewModelScope.launch {
            MediaHelper.saveJpegToGallery(appContext, resultBmp, styleId)
            creationsRepo.saveCreation(
                resultBitmap = resultBmp,
                originalBitmap = origBmp,
                styleId = styleId,
                backgroundTemplate = current.backgroundTemplate
            )
            val refreshed = creationsRepo.loadAll()
            _uiState.update {
                it.copy(
                    creations = refreshed,
                    confettiKey = it.confettiKey + 1
                )
            }
            showToast(appContext.getString(R.string.toast_saved))
        }
    }

    suspend fun buildShareIntent() = run {
        val current = _uiState.value
        val bmp = if (current.isTransformed && current.processedBitmap != null) {
            current.processedBitmap
        } else {
            current.originalBitmap
        } ?: return@run null
        MediaHelper.createShareIntent(appContext, bmp, current.currentStyleId ?: "photo")
    }

    fun setExportResolution(resolution: ExportResolution) {
        settingsStore.setExportResolution(resolution)
        _uiState.update {
            it.copy(
                exportResolution = resolution,
                maxDimension = resolution.maxDimension
            )
        }
    }

    fun deleteCreation(id: String) {
        viewModelScope.launch {
            val updated = creationsRepo.deleteCreation(id)
            _uiState.update { it.copy(creations = updated) }
            showToast("Deleted creation")
        }
    }

    fun downloadCreation(item: CreationItem) {
        viewModelScope.launch {
            val bmp = withContext(Dispatchers.IO) {
                BitmapFactory.decodeFile(item.resultFile(appContext).absolutePath)
            } ?: return@launch
            MediaHelper.saveJpegToGallery(appContext, bmp, item.styleId)
            showToast("Saved to Photo Library!")
        }
    }

    fun editCreationInStudio(item: CreationItem) {
        val origFile = item.originalFile(appContext)
        val sourcePath = if (origFile.exists()) origFile.absolutePath else item.resultFile(appContext).absolutePath
        val source = PortraitSource(
            id = "edit_${item.id}",
            title = "Edited Creation",
            filePath = sourcePath
        )
        _uiState.update { it.copy(activeTab = AppTab.Studio) }
        selectPortrait(source, autoStyleId = if (item.styleId != "original") item.styleId else null)
    }

    fun openStudioWithPreset(portrait: PortraitSource, styleId: String) {
        _uiState.update { it.copy(activeTab = AppTab.Studio) }
        selectPortrait(portrait, autoStyleId = styleId)
    }

    private fun loadPortraitBitmap(portrait: PortraitSource) {
        viewModelScope.launch {
            val bmp = decodePortrait(portrait)
            _uiState.update { it.copy(originalBitmap = bmp) }
        }
    }

    private suspend fun decodePortrait(portrait: PortraitSource): Bitmap? = withContext(Dispatchers.IO) {
        runCatching {
            when {
                portrait.assetPath != null -> ImageUtils.decodeAssetBitmap(appContext, portrait.assetPath)
                portrait.filePath != null -> BitmapFactory.decodeFile(portrait.filePath)
                else -> null
            }
        }.getOrNull()
    }

    private fun runPipeline(
        source: Bitmap,
        styleId: String,
        params: TuningParams,
        bgTemplate: String,
        onDone: (() -> Unit)? = null
    ) {
        processJob?.cancel()
        processJob = viewModelScope.launch {
            _uiState.update {
                it.copy(
                    isProcessing = true,
                    progressMessage = "Preparing AI model...",
                    progressPercent = 5
                )
            }
            try {
                val res = processor.processCartoonify(
                    sourceBitmap = source,
                    options = CartoonifyOptions(
                        styleId = styleId,
                        warpFactor = params.warpFactor,
                        chinTaper = params.chinTaper,
                        eyeMagnify = params.eyeMagnify,
                        enableFaceAlign = params.enableFaceAlign,
                        backgroundTemplate = bgTemplate,
                        lineStrength = params.lineStrength,
                        saturation = params.saturation,
                        brightness = params.brightness,
                        overlayPosterBadge = params.overlayPosterBadge,
                        overlayActionBox = params.overlayActionBox,
                        maxDimension = _uiState.value.maxDimension,
                        useNnapi = false
                    ),
                    onProgress = { msg, pct ->
                        _uiState.update { it.copy(progressMessage = msg, progressPercent = pct) }
                    }
                )
                _uiState.update {
                    it.copy(
                        processedBitmap = res.resultBitmap,
                        workingSourceBitmap = res.workingSourceBitmap,
                        landmarks = res.landmarks,
                        diagnostics = res.diagnostics,
                        isTransformed = true,
                        isProcessing = false
                    )
                }
                onDone?.invoke()
            } catch (e: Exception) {
                _uiState.update { it.copy(isProcessing = false) }
                showToast(appContext.getString(R.string.toast_failed))
            }
        }
    }

    override fun onCleared() {
        super.onCleared()
        onnxEngine.releaseSessions()
        faceDetector.close()
    }
}

