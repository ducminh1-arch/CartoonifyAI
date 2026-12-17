import Foundation
import SwiftUI
import UIKit
import CartoonifyCore

public enum AppTab: String, CaseIterable, Identifiable {
    case explore
    case studio
    case creations
    case settings

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .explore: return "Explore"
        case .studio: return "Studio"
        case .creations: return "Creations"
        case .settings: return "Settings"
        }
    }

    public var systemImage: String {
        switch self {
        case .explore: return "safari"
        case .studio: return "wand.and.stars"
        case .creations: return "photo.on.rectangle.angled"
        case .settings: return "gearshape"
        }
    }
}

public enum ComparisonMode: String, CaseIterable, Identifiable {
    case split
    case cartoon
    case pip

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .split: return "Split"
        case .cartoon: return "Cartoon"
        case .pip: return "PiP"
        }
    }

    public var systemImage: String {
        switch self {
        case .split: return "rectangle.split.2x1"
        case .cartoon: return "arrow.up.left.and.arrow.down.right"
        case .pip: return "pip"
        }
    }
}

public protocol CartoonProcessing {
    func processCartoonify(
        sourceImage: UIImage,
        options: CartoonifyOptions,
        onProgress: ((String, Int) -> Void)?
    ) throws -> CartoonifyResult
}

extension CartoonProcessor: CartoonProcessing {}

@MainActor
public final class StudioViewModel: ObservableObject {
    // MARK: - App Navigation & Global Modals
    @Published public var activeTab: AppTab = .studio
    @Published public var isProModalPresented: Bool = false
    @Published public var isDebugViewPresented: Bool = false

    // MARK: - Studio Canvas & Images
    @Published public var selectedPortraitId: String?
    @Published public var selectedPortraitTitle: String = ""
    @Published public var sourceImage: UIImage?
    @Published public var processedImage: UIImage?
    @Published public var workingSourceImage: UIImage?
    @Published public var isTransformed: Bool = false

    // MARK: - Style, Background & Tuning
    @Published public var selectedStyle: CartoonStyle?
    @Published public var selectedBackground: BackgroundTemplate = BackgroundTemplates.all[0]
    @Published public var tuningParams: TuningParams = TuningParams()
    @Published public var isTuningExpanded: Bool = false
    @Published public var useCoreML: Bool = false {
        didSet { settingsStore.useCoreML = useCoreML }
    }
    @Published public var exportResolution: ExportResolution = .fhd1080 {
        didSet { settingsStore.exportResolution = exportResolution }
    }
    @Published public var defaultFaceAlign: Bool = true {
        didSet { settingsStore.defaultFaceAlign = defaultFaceAlign }
    }
    @Published public var defaultShowLandmarks: Bool = false {
        didSet { settingsStore.defaultShowLandmarks = defaultShowLandmarks }
    }
    @Published public var isProUnlocked: Bool = false {
        didSet { settingsStore.isProUnlocked = isProUnlocked }
    }

    // MARK: - Comparison & Landmarks Overlay
    @Published public var comparisonMode: ComparisonMode = .split
    @Published public var splitPosition: Double = 0.5
    @Published public var landmarks: FaceLandmarks?
    @Published public var diagnostics: CartoonifyDiagnostics?

    // MARK: - Processing, Feedback & Sheets
    @Published public var isProcessing: Bool = false
    @Published public var progressMessage: String = ""
    @Published public var progressPercent: Int = 0
    @Published public var errorMessage: String?
    @Published public var toastMessage: String?
    @Published public var confettiTrigger: Int = 0

    @Published public var isCameraPresented: Bool = false
    @Published public var isPhotoPickerPresented: Bool = false
    @Published public var isSharePresented: Bool = false
    @Published public var shareImage: UIImage?

    // MARK: - Creations
    @Published public private(set) var creations: [CreationItem] = []

    // MARK: - Dependencies & Tasks
    private let processorFactory: () -> CartoonProcessing
    private let creationsStore: CreationsStore
    private let settingsStore: SettingsStore
    private let photoLibraryService: PhotoLibrarySaving
    private let debounceNanoseconds: UInt64

    private var debounceTask: Task<Void, Never>?
    private var processingTask: Task<Void, Never>?
    private var toastTask: Task<Void, Never>?
    private var hasUserEditedTuningForCurrentStyle: Bool = false
    private var renderGeneration: UInt64 = 0
    private var lastRenderedMaxDimension: Int = 0
    public let previewMaxDimensionCap: Int = 720

    public convenience init() {
        let engine = OnnxEngine()
        self.init(
            processorFactory: { CartoonProcessor(onnxEngine: engine) },
            creationsStore: CreationsStore(),
            settingsStore: SettingsStore(),
            photoLibraryService: PhotoLibraryService(),
            debounceNanoseconds: 300_000_000,
            loadInitialSample: true
        )
    }

    public init(
        processorFactory: @escaping () -> CartoonProcessing,
        creationsStore: CreationsStore,
        settingsStore: SettingsStore = SettingsStore(),
        photoLibraryService: PhotoLibrarySaving = PhotoLibraryService(),
        debounceNanoseconds: UInt64 = 300_000_000,
        loadInitialSample: Bool = true
    ) {
        self.processorFactory = processorFactory
        self.creationsStore = creationsStore
        self.settingsStore = settingsStore
        self.photoLibraryService = photoLibraryService
        self.debounceNanoseconds = debounceNanoseconds

        self.useCoreML = settingsStore.useCoreML
        self.exportResolution = settingsStore.exportResolution
        self.defaultFaceAlign = settingsStore.defaultFaceAlign
        self.defaultShowLandmarks = settingsStore.defaultShowLandmarks
        self.isProUnlocked = settingsStore.isProUnlocked
        self.tuningParams = TuningParams(
            enableFaceAlign: settingsStore.defaultFaceAlign,
            showLandmarks: settingsStore.defaultShowLandmarks
        )

        self.creations = creationsStore.loadAll()

        if loadInitialSample, let firstSample = SamplePortraits.all.first {
            selectSamplePortrait(firstSample)
        }
    }

    deinit {
        debounceTask?.cancel()
        processingTask?.cancel()
        toastTask?.cancel()
    }

    // MARK: - Portrait Selection & Input

    public func selectSamplePortrait(_ sample: SamplePortrait) {
        cancelPendingProcessing()
        selectedPortraitId = sample.id
        selectedPortraitTitle = sample.title
        sourceImage = ImageUtils.loadSampleImage(fileName: sample.imageFileName)
        resetTransformationState()
    }

    public func setCustomSourceImage(_ image: UIImage, title: String = "Your Photo", idPrefix: String = "custom") {
        cancelPendingProcessing()
        let normalized = image.normalizedOrientation()
        selectedPortraitId = "\(idPrefix)_\(Int(Date().timeIntervalSince1970 * 1000))"
        selectedPortraitTitle = title
        sourceImage = normalized
        resetTransformationState()
    }

    public func handlePickedPhoto(_ image: UIImage) {
        setCustomSourceImage(image, title: "Uploaded Photo", idPrefix: "custom")
        showToast("Photo uploaded! Choose a cartoon style below.")
    }

    public func handleCapturedPhoto(_ image: UIImage) {
        isCameraPresented = false
        setCustomSourceImage(image, title: "Camera Selfie", idPrefix: "selfie")
        showToast("Photo captured! Choose a cartoon style below.")
    }

    public func revertToOriginal() {
        cancelPendingProcessing()
        isTransformed = false
        errorMessage = nil
        showToast("Reverted to original photo")
    }

    // MARK: - Style, Background & Tuning Changes (with 300ms Debounce)

    public func selectStyle(_ style: CartoonStyle) {
        selectedStyle = style
        hasUserEditedTuningForCurrentStyle = false
        tuningParams = tuningParams.applyingStyle(style)
        errorMessage = nil

        guard sourceImage != nil else { return }

        if let sampleId = selectedPortraitId,
           let sample = SamplePortraits.find(id: sampleId),
           selectedBackground.id == "none",
           let curatedFile = sample.styleArtworks[style.id],
           let curatedImage = ImageUtils.loadSampleImage(fileName: curatedFile) {
            cancelPendingProcessing()
            processedImage = curatedImage
            workingSourceImage = sourceImage
            lastRenderedMaxDimension = exportResolution.maxDimension
            isTransformed = true
            isProcessing = false
            showToast("✨ Switched to \(style.name)!")
            if tuningParams.showLandmarks {
                detectLandmarksForPreviewIfNeeded()
            }
            return
        }

        scheduleDebouncedProcessing(toastOnComplete: "✨ Applied \(style.name)!", isInteractivePreview: false)
    }

    public func selectBackground(_ template: BackgroundTemplate) {
        selectedBackground = template
        errorMessage = nil
        guard selectedStyle != nil, isTransformed || sourceImage != nil else { return }
        scheduleDebouncedProcessing(toastOnComplete: nil, isInteractivePreview: false)
    }

    public func updateTuning(_ update: (inout TuningParams) -> Void) {
        let previous = tuningParams
        var next = previous
        update(&next)
        tuningParams = next

        var prevWithoutLandmarks = previous
        prevWithoutLandmarks.showLandmarks = next.showLandmarks
        let landmarkToggleOnly = (next.showLandmarks != previous.showLandmarks) && (prevWithoutLandmarks == next)

        if landmarkToggleOnly {
            if next.showLandmarks && landmarks == nil {
                detectLandmarksForPreviewIfNeeded()
            }
            return
        }

        hasUserEditedTuningForCurrentStyle = true
        guard isTransformed, selectedStyle != nil else { return }
        scheduleDebouncedProcessing(toastOnComplete: nil, isInteractivePreview: true)
    }

    public func setShowLandmarks(_ enabled: Bool) {
        updateTuning { $0.showLandmarks = enabled }
    }

    public func setOverlayPosterBadge(_ enabled: Bool) {
        updateTuning { $0.overlayPosterBadge = enabled }
    }

    public func setOverlayActionBox(_ enabled: Bool) {
        updateTuning { $0.overlayActionBox = enabled }
    }

    public func resetTuningParams() {
        var defaults = TuningParams(
            enableFaceAlign: defaultFaceAlign,
            showLandmarks: defaultShowLandmarks
        )
        if let style = selectedStyle {
            defaults = defaults.applyingStyle(style)
        }
        tuningParams = defaults
        hasUserEditedTuningForCurrentStyle = false
        guard isTransformed, selectedStyle != nil else { return }
        scheduleDebouncedProcessing(toastOnComplete: "Reset tuning to defaults", isInteractivePreview: false)
    }

    public func openStudioWithPreset(sample: SamplePortrait, style: CartoonStyle, customImageFileName: String? = nil) {
        if let customImageFileName, let customImg = ImageUtils.loadSampleImage(fileName: customImageFileName) {
            cancelPendingProcessing()
            selectedPortraitId = sample.id
            selectedPortraitTitle = sample.title
            sourceImage = customImg
            resetTransformationState()
        } else {
            selectSamplePortrait(sample)
        }
        activeTab = .studio
        selectStyle(style)
    }

    public func setSplitPosition(_ value: Double) {
        splitPosition = min(max(value, 0.0), 1.0)
    }

    // MARK: - Debounced Swift Concurrency Pipeline Execution

    public func scheduleDebouncedProcessing(toastOnComplete: String?, isInteractivePreview: Bool = false) {
        debounceTask?.cancel()
        renderGeneration &+= 1
        let scheduledGeneration = renderGeneration
        let delay = debounceNanoseconds

        debounceTask = Task { [weak self] in
            if delay > 0 {
                do {
                    try await Task.sleep(nanoseconds: delay)
                } catch {
                    return
                }
            }
            guard let self, !Task.isCancelled, scheduledGeneration == self.renderGeneration else { return }
            self.executeProcessing(
                toastOnComplete: toastOnComplete,
                targetMaxDimension: isInteractivePreview
                    ? min(self.previewMaxDimensionCap, self.exportResolution.maxDimension)
                    : self.exportResolution.maxDimension,
                generation: scheduledGeneration
            )
        }
    }

    private func executeProcessing(toastOnComplete: String?, targetMaxDimension: Int, generation: UInt64) {
        guard let style = selectedStyle else { return }
        guard let inputImage = resolveProcessingInputImage() else { return }

        processingTask?.cancel()
        let currentParams = tuningParams
        let currentBgId = selectedBackground.id
        let useCoreMLFlag = useCoreML
        let factory = processorFactory

        isProcessing = true
        errorMessage = nil
        progressMessage = "Preparing AI model..."
        progressPercent = 5

        let options = CartoonifyOptions(
            styleId: style.id,
            warpFactor: currentParams.warpFactor,
            chinTaper: currentParams.chinTaper,
            eyeMagnify: currentParams.eyeMagnify,
            enableFaceAlign: currentParams.enableFaceAlign,
            backgroundTemplate: currentBgId,
            lineStrength: currentParams.lineStrength,
            saturation: currentParams.saturation,
            brightness: currentParams.brightness,
            overlayPosterBadge: currentParams.overlayPosterBadge,
            overlayActionBox: currentParams.overlayActionBox,
            maxDimension: targetMaxDimension,
            useCoreML: useCoreMLFlag
        )

        processingTask = Task { [weak self] in
            let outcome: Result<CartoonifyResult, Error> = await Task.detached(priority: .userInitiated) {
                let processor = factory()
                do {
                    try Task.checkCancellation()
                    let result = try processor.processCartoonify(sourceImage: inputImage, options: options) { msg, pct in
                        Task { @MainActor [weak self] in
                            guard let self, !Task.isCancelled, generation == self.renderGeneration else { return }
                            self.progressMessage = msg
                            self.progressPercent = pct
                        }
                    }
                    try Task.checkCancellation()
                    return .success(result)
                } catch {
                    return .failure(error)
                }
            }.value

            guard let self, !Task.isCancelled, generation == self.renderGeneration else { return }
            self.isProcessing = false

            switch outcome {
            case .success(let res):
                self.processedImage = res.resultImage
                self.workingSourceImage = res.workingSourceImage
                self.landmarks = res.landmarks
                self.diagnostics = res.diagnostics
                self.lastRenderedMaxDimension = targetMaxDimension
                self.isTransformed = true
                self.progressPercent = 100
                if let toastOnComplete {
                    self.showToast(toastOnComplete)
                }
            case .failure(let error):
                if error is CancellationError {
                    return
                }
                self.errorMessage = "Failed to process image: \(error.localizedDescription)"
                self.showToast("Failed to process image. Please try another.")
            }
        }
    }

    private func resolveProcessingInputImage() -> UIImage? {
        if let sampleId = selectedPortraitId,
           let sample = SamplePortraits.find(id: sampleId),
           !hasUserEditedTuningForCurrentStyle,
           let baseCartoon = ImageUtils.loadSampleImage(fileName: sample.resultFileName) {
            return baseCartoon
        }
        return sourceImage
    }

    private func detectLandmarksForPreviewIfNeeded() {
        guard let image = workingSourceImage ?? sourceImage else { return }
        Task.detached(priority: .userInitiated) { [weak self] in
            let scaled = ImageUtils.scaleToMaxDimension(image, maxDimension: 1080)
            guard let converted = ImageUtils.uiImageToRgba(scaled) else { return }
            let detected = VisionFaceDetector.detectFaceLandmarks(image: scaled, rgba: converted.rgba)
            let diag = CartoonifyDiagnostics(
                detected: detected.landmarks.detected,
                angleDeg: detected.landmarks.angleDeg,
                confidence: detected.landmarks.confidence,
                detectorName: detected.detectorName
            )
            await MainActor.run { [weak self] in
                guard let self else { return }
                self.workingSourceImage = scaled
                self.landmarks = detected.landmarks
                self.diagnostics = diag
            }
        }
    }

    // MARK: - Save & Share & Creations Persistence

    public var activeDisplayImage: UIImage? {
        if isTransformed, let processedImage {
            return processedImage
        }
        return sourceImage
    }

    public func prepareShare() {
        guard activeDisplayImage != nil else {
            showToast("No image available to share")
            return
        }
        Task { [weak self] in
            guard let self else { return }
            guard let exportImg = await self.resolveExportImage() else { return }
            self.shareImage = exportImg
            self.isSharePresented = true
        }
    }

    public func prepareShare(image: UIImage) {
        shareImage = image
        isSharePresented = true
    }

    public func saveCreationToPhotos(_ item: CreationItem) {
        guard let image = creationsStore.loadResultImage(for: item) else {
            showToast("Could not load saved creation")
            return
        }
        Task { [weak self] in
            guard let self else { return }
            do {
                try await self.photoLibraryService.saveImage(image)
                self.showToast("Saved to Photo Library!")
            } catch {
                self.errorMessage = error.localizedDescription
                self.showToast("Photo Library permission required")
            }
        }
    }

    public func saveToPhotosAndCreations() {
        guard activeDisplayImage != nil else { return }
        let originalImg = sourceImage
        let styleId = selectedStyle?.id ?? "original"
        let bgId = selectedBackground.id

        Task { [weak self] in
            guard let self else { return }
            guard let resultImg = await self.resolveExportImage() else { return }
            let orig = originalImg ?? resultImg
            do {
                try await self.photoLibraryService.saveImage(resultImg)
                _ = try self.saveCreationToStoreOnly(
                    resultImage: resultImg,
                    originalImage: orig,
                    styleId: styleId,
                    backgroundTemplate: bgId
                )
                self.confettiTrigger += 1
                self.showToast("Saved to Photo Library & Creations!")
            } catch let saveError as PhotoLibrarySaveError {
                // Still save locally to Creations even if Photo Library permission was denied
                _ = try? self.saveCreationToStoreOnly(
                    resultImage: resultImg,
                    originalImage: orig,
                    styleId: styleId,
                    backgroundTemplate: bgId
                )
                self.errorMessage = saveError.localizedDescription
                self.showToast("Saved to Creations (Photos permission needed)")
            } catch {
                self.errorMessage = error.localizedDescription
                self.showToast("Failed to save creation")
            }
        }
    }

    public func resolveExportImage() async -> UIImage? {
        guard isTransformed,
              let style = selectedStyle,
              lastRenderedMaxDimension < exportResolution.maxDimension,
              let inputImage = resolveProcessingInputImage() else {
            return activeDisplayImage
        }

        let targetDim = exportResolution.maxDimension
        let params = tuningParams
        let bgId = selectedBackground.id
        let useCoreMLFlag = useCoreML
        let factory = processorFactory

        isProcessing = true
        progressMessage = "Exporting \(exportResolution.label)..."
        progressPercent = 20

        let options = CartoonifyOptions(
            styleId: style.id,
            warpFactor: params.warpFactor,
            chinTaper: params.chinTaper,
            eyeMagnify: params.eyeMagnify,
            enableFaceAlign: params.enableFaceAlign,
            backgroundTemplate: bgId,
            lineStrength: params.lineStrength,
            saturation: params.saturation,
            brightness: params.brightness,
            overlayPosterBadge: params.overlayPosterBadge,
            overlayActionBox: params.overlayActionBox,
            maxDimension: targetDim,
            useCoreML: useCoreMLFlag
        )

        let outcome: Result<CartoonifyResult, Error> = await Task.detached(priority: .userInitiated) {
            let processor = factory()
            do {
                let res = try processor.processCartoonify(sourceImage: inputImage, options: options, onProgress: nil)
                return .success(res)
            } catch {
                return .failure(error)
            }
        }.value

        isProcessing = false
        switch outcome {
        case .success(let res):
            processedImage = res.resultImage
            workingSourceImage = res.workingSourceImage
            landmarks = res.landmarks
            diagnostics = res.diagnostics
            lastRenderedMaxDimension = targetDim
            progressPercent = 100
            return res.resultImage
        case .failure(let error):
            errorMessage = "Export failed: \(error.localizedDescription)"
            return activeDisplayImage
        }
    }

    @discardableResult
    public func saveCreationToStoreOnly(
        resultImage: UIImage,
        originalImage: UIImage,
        styleId: String,
        backgroundTemplate: String
    ) throws -> CreationItem {
        let item = try creationsStore.saveCreation(
            resultImage: resultImage,
            originalImage: originalImage,
            styleId: styleId,
            backgroundTemplate: backgroundTemplate
        )
        creations = creationsStore.loadAll()
        return item
    }

    public func deleteCreation(id: String) {
        do {
            creations = try creationsStore.deleteCreation(id: id)
            showToast("Creation deleted")
        } catch {
            errorMessage = "Failed to delete creation: \(error.localizedDescription)"
        }
    }

    public func loadCreationIntoStudio(_ item: CreationItem) {
        let orig = creationsStore.loadOriginalImage(for: item) ?? creationsStore.loadResultImage(for: item)
        guard let orig else { return }
        setCustomSourceImage(orig, title: "Saved Creation", idPrefix: "edit")
        if let bg = BackgroundTemplates.find(id: item.backgroundTemplate) {
            selectedBackground = bg
        }
        activeTab = .studio
        if let style = Styles.find(id: item.styleId) {
            selectStyle(style)
        }
    }

    public func loadResultImage(for item: CreationItem) -> UIImage? {
        creationsStore.loadResultImage(for: item)
    }

    public func loadOriginalImage(for item: CreationItem) -> UIImage? {
        creationsStore.loadOriginalImage(for: item)
    }

    public func clearAllCreations() {
        do {
            creations = try creationsStore.clearAll()
            showToast("Cleared all saved creations")
        } catch {
            errorMessage = "Failed to clear creations: \(error.localizedDescription)"
        }
    }

    public func creationsDiskUsageBytes() -> UInt64 {
        creationsStore.totalDiskUsageBytes()
    }

    public func unlockPro() {
        isProUnlocked = true
        showToast("Cartoonify PRO unlocked!")
    }

    public func restorePurchases() {
        isProUnlocked = true
        showToast("PRO purchases restored!")
    }

    public func setDefaultFaceAlign(_ enabled: Bool) {
        defaultFaceAlign = enabled
        tuningParams.enableFaceAlign = enabled
    }

    public func setDefaultShowLandmarks(_ enabled: Bool) {
        defaultShowLandmarks = enabled
        setShowLandmarks(enabled)
    }

    // MARK: - Helpers

    public func showToast(_ message: String) {
        toastTask?.cancel()
        toastMessage = message
        toastTask = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: 3_000_000_000)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            self?.toastMessage = nil
        }
    }

    public func dismissError() {
        errorMessage = nil
    }

    private func resetTransformationState() {
        isTransformed = false
        processedImage = nil
        workingSourceImage = nil
        selectedStyle = nil
        landmarks = nil
        diagnostics = nil
        errorMessage = nil
        hasUserEditedTuningForCurrentStyle = false
        lastRenderedMaxDimension = 0
    }

    private func cancelPendingProcessing() {
        renderGeneration &+= 1
        debounceTask?.cancel()
        processingTask?.cancel()
        isProcessing = false
    }
}
