import XCTest
import UIKit
import CartoonifyCore
@testable import Cartoonify

final class CartoonifyAppTests: XCTestCase {

    private var tempCreationsDir: URL!

    override func setUpWithError() throws {
        try super.setUpWithError()
        tempCreationsDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("CartoonifyTests_\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempCreationsDir, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        if let tempCreationsDir {
            try? FileManager.default.removeItem(at: tempCreationsDir)
        }
        try super.tearDownWithError()
    }

    private func makeTestImage(width: Int = 64, height: Int = 48, color: UIColor = UIColor(red: 0.85, green: 0.65, blue: 0.55, alpha: 1.0)) -> UIImage {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1.0
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format)
        return renderer.image { ctx in
            color.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    // MARK: - Existing Phase 2 & Phase 3 Tests

    func testRgbaRoundTripPreservesDimensions() {
        let img = makeTestImage(width: 64, height: 48)
        guard let converted = ImageUtils.uiImageToRgba(img) else {
            XCTFail("Failed to convert UIImage to RGBA")
            return
        }
        XCTAssertEqual(64, converted.width)
        XCTAssertEqual(48, converted.height)
        XCTAssertEqual(64 * 48 * 4, converted.rgba.count)

        let roundTripped = ImageUtils.rgbaToUIImage(rgba: converted.rgba, width: 64, height: 48)
        XCTAssertNotNil(roundTripped)
        XCTAssertEqual(64, roundTripped?.cgImage?.width)
        XCTAssertEqual(48, roundTripped?.cgImage?.height)
    }

    func testScaleToMaxDimensionPreservesAspectRatio() {
        let img = makeTestImage(width: 200, height: 100)
        let scaled = ImageUtils.scaleToMaxDimension(img, maxDimension: 100)
        XCTAssertEqual(100, scaled.cgImage?.width)
        XCTAssertEqual(50, scaled.cgImage?.height)
    }

    func testClassicPipelineRunsThroughCartoonProcessor() throws {
        let img = makeTestImage(width: 64, height: 64)
        let processor = CartoonProcessor(onnxEngine: OnnxEngine())
        let options = CartoonifyOptions(styleId: "cartoon_avatar", maxDimension: 64)
        let result = try processor.processCartoonify(sourceImage: img, options: options)
        XCTAssertEqual(64, result.resultImage.cgImage?.width)
        XCTAssertEqual(64, result.resultImage.cgImage?.height)
        XCTAssertFalse(result.usedClassicFallback)
    }

    func testAllBackgroundTemplatesRenderExpectedDimensions() {
        let img = makeTestImage(width: 120, height: 150)
        for tpl in BackgroundTemplates.all {
            let out = BackgroundRenderer.compositeWithBackground(foreground: img, templateId: tpl.id)
            XCTAssertEqual(120, out.cgImage?.width, "Width mismatch for \(tpl.id)")
            XCTAssertEqual(150, out.cgImage?.height, "Height mismatch for \(tpl.id)")
        }
    }

    func testAllStyleOverlaysRenderExpectedDimensions() {
        let img = makeTestImage(width: 120, height: 150)
        for style in Styles.all {
            let out1 = OverlayRenderer.applyStyleOverlay(source: img, styleId: style.id, overlayPosterBadge: true, overlayActionBox: true)
            XCTAssertEqual(120, out1.cgImage?.width, "Overlay width mismatch for \(style.id)")
            XCTAssertEqual(150, out1.cgImage?.height, "Overlay height mismatch for \(style.id)")

            let out2 = OverlayRenderer.applyStyleOverlay(source: img, styleId: style.id, overlayPosterBadge: true, overlayActionBox: true)
            XCTAssertEqual(
                ImageUtils.uiImageToRgba(out1)?.rgba,
                ImageUtils.uiImageToRgba(out2)?.rgba,
                "Overlay should be deterministic for \(style.id)"
            )
        }
    }

    // MARK: - Phase 4: CreationsStore Persistence Tests

    func testCreationsStoreSaveLoadAndDeletePersistence() throws {
        let store = CreationsStore(directoryURL: tempCreationsDir)
        XCTAssertTrue(store.loadAll().isEmpty)

        let orig = makeTestImage(width: 48, height: 64, color: .systemBlue)
        let result = makeTestImage(width: 48, height: 64, color: .systemCyan)

        let saved1 = try store.saveCreation(
            resultImage: result,
            originalImage: orig,
            styleId: "anime",
            backgroundTemplate: "tokyo_sunset"
        )
        let saved2 = try store.saveCreation(
            resultImage: result,
            originalImage: orig,
            styleId: "cyberpunk",
            backgroundTemplate: "cyber_grid"
        )

        let reloaded = store.loadAll()
        XCTAssertEqual(2, reloaded.count)
        // Newest-first ordering
        XCTAssertEqual(saved2.id, reloaded[0].id)
        XCTAssertEqual(saved1.id, reloaded[1].id)
        XCTAssertEqual("cyberpunk", reloaded[0].styleId)
        XCTAssertEqual("cyber_grid", reloaded[0].backgroundTemplate)

        XCTAssertNotNil(store.loadResultImage(for: saved1))
        XCTAssertNotNil(store.loadOriginalImage(for: saved1))
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.resultFileURL(for: saved1).path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.originalFileURL(for: saved1).path))

        let remaining = try store.deleteCreation(id: saved1.id)
        XCTAssertEqual(1, remaining.count)
        XCTAssertEqual(saved2.id, remaining[0].id)
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.resultFileURL(for: saved1).path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.originalFileURL(for: saved1).path))
    }

    // MARK: - Phase 4: StudioViewModel State Transitions & Debounced Processing

    @MainActor
    func testStudioViewModelStateTransitionsAndRevert() async throws {
        let recorder = MockCartoonProcessorRecorder(outputImage: makeTestImage(width: 64, height: 64, color: .systemPink))
        let store = CreationsStore(directoryURL: tempCreationsDir)
        let vm = StudioViewModel(
            processorFactory: { recorder },
            creationsStore: store,
            photoLibraryService: MockPhotoLibraryService(),
            debounceNanoseconds: 30_000_000,
            loadInitialSample: false
        )

        XCTAssertEqual(.studio, vm.activeTab)
        XCTAssertEqual(.split, vm.comparisonMode)
        XCTAssertEqual(0.5, vm.splitPosition, accuracy: 0.001)
        XCTAssertFalse(vm.isTransformed)
        XCTAssertEqual(11, Styles.all.count)
        XCTAssertEqual(8, BackgroundTemplates.all.count)

        vm.setSplitPosition(1.5)
        XCTAssertEqual(1.0, vm.splitPosition, accuracy: 0.001)
        vm.setSplitPosition(-0.5)
        XCTAssertEqual(0.0, vm.splitPosition, accuracy: 0.001)

        let source = makeTestImage(width: 64, height: 64, color: .systemOrange)
        vm.setCustomSourceImage(source, title: "Test Selfie")
        XCTAssertNotNil(vm.sourceImage)
        XCTAssertFalse(vm.isTransformed)

        guard let comicStyle = Styles.find(id: "comic_book") else {
            XCTFail("Missing comic_book style")
            return
        }
        vm.selectStyle(comicStyle)
        XCTAssertEqual("comic_book", vm.selectedStyle?.id)

        try await Task.sleep(nanoseconds: 120_000_000)

        XCTAssertTrue(vm.isTransformed)
        XCTAssertNotNil(vm.processedImage)
        XCTAssertEqual(1, recorder.recordedOptions.count)
        XCTAssertEqual("comic_book", recorder.recordedOptions.first?.styleId)

        // Toggling showLandmarks alone should NOT re-run CartoonProcessor when landmarks already exist
        let countBeforeToggle = recorder.recordedOptions.count
        vm.setShowLandmarks(true)
        try await Task.sleep(nanoseconds: 80_000_000)
        XCTAssertTrue(vm.tuningParams.showLandmarks)
        XCTAssertEqual(countBeforeToggle, recorder.recordedOptions.count)

        // Reverting restores untransformed state
        vm.revertToOriginal()
        XCTAssertFalse(vm.isTransformed)
    }

    @MainActor
    func testStudioViewModelDebouncesRapidTuningAndBackgroundChanges() async throws {
        let recorder = MockCartoonProcessorRecorder(outputImage: makeTestImage(width: 64, height: 64, color: .systemTeal))
        let store = CreationsStore(directoryURL: tempCreationsDir)
        let vm = StudioViewModel(
            processorFactory: { recorder },
            creationsStore: store,
            photoLibraryService: MockPhotoLibraryService(),
            debounceNanoseconds: 300_000_000,
            loadInitialSample: false
        )

        vm.setCustomSourceImage(makeTestImage(width: 64, height: 64), title: "Debounce Portrait")
        guard let style = Styles.find(id: "caricature") else {
            XCTFail("Missing caricature style")
            return
        }

        // Initial style selection
        vm.selectStyle(style)
        try await Task.sleep(nanoseconds: 420_000_000)
        XCTAssertEqual(1, recorder.recordedOptions.count)
        XCTAssertTrue(vm.isTransformed)

        // Rapid slider drags + background switch within 300ms window should coalesce to 1 render
        vm.updateTuning { $0.warpFactor = 0.4 }
        try await Task.sleep(nanoseconds: 40_000_000)
        vm.updateTuning { $0.warpFactor = 0.65 }
        try await Task.sleep(nanoseconds: 40_000_000)
        vm.updateTuning { $0.warpFactor = 0.90; $0.lineStrength = 1.25 }
        if let neonBg = BackgroundTemplates.find(id: "cyber_grid") {
            vm.selectBackground(neonBg)
        }

        // Before 300ms has elapsed after the last edit, no new render should have fired yet
        try await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertEqual(1, recorder.recordedOptions.count)

        // Wait past the 300ms debounce window
        try await Task.sleep(nanoseconds: 320_000_000)
        XCTAssertEqual(2, recorder.recordedOptions.count)
        let lastOptions = recorder.recordedOptions.last
        XCTAssertEqual(0.90, lastOptions?.warpFactor ?? 0, accuracy: 0.001)
        XCTAssertEqual(1.25, lastOptions?.lineStrength ?? 0, accuracy: 0.001)
        XCTAssertEqual("cyber_grid", lastOptions?.backgroundTemplate)
    }

    @MainActor
    func testStudioViewModelSavesAndDeletesCreationInStore() throws {
        let recorder = MockCartoonProcessorRecorder(outputImage: makeTestImage(width: 64, height: 64))
        let store = CreationsStore(directoryURL: tempCreationsDir)
        let vm = StudioViewModel(
            processorFactory: { recorder },
            creationsStore: store,
            photoLibraryService: MockPhotoLibraryService(),
            debounceNanoseconds: 50_000_000,
            loadInitialSample: false
        )

        let orig = makeTestImage(width: 64, height: 64, color: .white)
        let res = makeTestImage(width: 64, height: 64, color: .purple)

        let saved = try vm.saveCreationToStoreOnly(
            resultImage: res,
            originalImage: orig,
            styleId: "game_poster",
            backgroundTemplate: "riviera_palms"
        )
        XCTAssertEqual(1, vm.creations.count)
        XCTAssertEqual(saved.id, vm.creations.first?.id)

        vm.deleteCreation(id: saved.id)
        XCTAssertTrue(vm.creations.isEmpty)
        XCTAssertTrue(store.loadAll().isEmpty)
    }
}

// MARK: - Test Doubles

private final class MockCartoonProcessorRecorder: CartoonProcessing {
    private let lock = NSLock()
    private let outputImage: UIImage
    private(set) var recordedOptions: [CartoonifyOptions] = []

    init(outputImage: UIImage) {
        self.outputImage = outputImage
    }

    func processCartoonify(
        sourceImage: UIImage,
        options: CartoonifyOptions,
        onProgress: ((String, Int) -> Void)?
    ) throws -> CartoonifyResult {
        lock.lock()
        recordedOptions.append(options)
        lock.unlock()

        onProgress?("Mock processing...", 50)
        onProgress?("Done", 100)

        let bbox = BoundingBox(x: 12, y: 10, width: 40, height: 44)
        let landmarks = Landmarks.fillMissingLandmarks(bbox: bbox)
        return CartoonifyResult(
            resultImage: outputImage,
            workingSourceImage: sourceImage,
            landmarks: landmarks,
            diagnostics: CartoonifyDiagnostics(detected: true, angleDeg: 0.0, confidence: 0.99, detectorName: "MockDetector"),
            processingTimeMs: 12,
            modelUsed: "MockModel",
            delegateUsed: "MockDelegate",
            usedClassicFallback: false
        )
    }
}

private final class MockPhotoLibraryService: PhotoLibrarySaving {
    func saveImage(_ image: UIImage) async throws {}
}
