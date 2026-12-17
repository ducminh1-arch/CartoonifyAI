import Foundation
import UIKit
#if canImport(onnxruntime_objc)
import onnxruntime_objc
#else
import onnxruntime
#endif
import CartoonifyCore

public struct InferenceResult {
    public let rgba: [UInt8]
    public let modelFileName: String
    public let delegate: String
    public let inputWidth: Int
    public let inputHeight: Int
}

public final class OnnxEngine {
    private struct SessionKey: Hashable {
        let model: AiModel
        let useCoreML: Bool
    }

    private struct CachedSession {
        let session: ORTSession
        let inputName: String
        let outputName: String
        let delegateLabel: String
    }

    private var env: ORTEnv?
    private var sessionCache: [SessionKey: CachedSession] = [:]
    private let lock = NSLock()
    private var memoryObserver: NSObjectProtocol?

    public init() {
        memoryObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            self?.releaseSessions()
        }
    }

    deinit {
        if let observer = memoryObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        releaseSessions()
    }

    public func runInference(
        rgba: [UInt8],
        width: Int,
        height: Int,
        model: AiModel,
        useCoreML: Bool = false,
        onProgress: ((String, Int) -> Void)? = nil
    ) throws -> InferenceResult {
        guard let fileName = model.fileName else {
            throw NSError(domain: "OnnxEngine", code: -1, userInfo: [NSLocalizedDescriptionKey: "Style has no ONNX model"])
        }

        onProgress?("Loading \(fileName)...", 25)
        let cached = try getOrCreateSession(model: model, fileName: fileName, useCoreML: useCoreML)

        let aspect = TensorIO.computeAspectPreservingSize(width: width, height: height, longSide: 512, multipleOf: 8)
        onProgress?("Running neural network (\(aspect.width)×\(aspect.height))...", 55)

        do {
            return try runWithShape(
                cached: cached,
                rgba: rgba,
                origWidth: width,
                origHeight: height,
                targetW: aspect.width,
                targetH: aspect.height,
                fileName: fileName
            )
        } catch {
            if aspect.width != 512 || aspect.height != 512 {
                onProgress?("Retrying at 512×512...", 65)
                do {
                    return try runWithShape(
                        cached: cached,
                        rgba: rgba,
                        origWidth: width,
                        origHeight: height,
                        targetW: 512,
                        targetH: 512,
                        fileName: fileName
                    )
                } catch {
                    if useCoreML {
                        let cpuCached = try getOrCreateSession(model: model, fileName: fileName, useCoreML: false)
                        return try runWithShape(
                            cached: cpuCached,
                            rgba: rgba,
                            origWidth: width,
                            origHeight: height,
                            targetW: aspect.width,
                            targetH: aspect.height,
                            fileName: fileName
                        )
                    }
                    throw error
                }
            } else if useCoreML {
                let cpuCached = try getOrCreateSession(model: model, fileName: fileName, useCoreML: false)
                return try runWithShape(
                    cached: cpuCached,
                    rgba: rgba,
                    origWidth: width,
                    origHeight: height,
                    targetW: 512,
                    targetH: 512,
                    fileName: fileName
                )
            }
            throw error
        }
    }

    private func runWithShape(
        cached: CachedSession,
        rgba: [UInt8],
        origWidth: Int,
        origHeight: Int,
        targetW: Int,
        targetH: Int,
        fileName: String
    ) throws -> InferenceResult {
        try autoreleasepool {
            let preprocessed = TensorIO.preprocessImage(
                rgba: rgba,
                width: origWidth,
                height: origHeight,
                targetWidth: targetW,
                targetHeight: targetH,
                layout: .nhwc
            )

            let byteCount = preprocessed.data.count * MemoryLayout<Float>.size
            let inputData = NSMutableData(capacity: byteCount) ?? NSMutableData()
            preprocessed.data.withUnsafeBufferPointer { ptr in
                if let base = ptr.baseAddress {
                    inputData.append(base, length: byteCount)
                }
            }

            let inputShape: [NSNumber] = preprocessed.dims.map { NSNumber(value: $0) }
            let inputTensor = try ORTValue(
                tensorData: inputData,
                elementType: .float,
                shape: inputShape
            )

            let outputs = try cached.session.run(
                withInputs: [cached.inputName: inputTensor],
                outputNames: [cached.outputName],
                runOptions: nil
            )

            guard let outTensor = outputs[cached.outputName] else {
                throw NSError(domain: "OnnxEngine", code: -2, userInfo: [NSLocalizedDescriptionKey: "Missing output tensor \(cached.outputName)"])
            }

            let typeInfo = try outTensor.tensorTypeAndShapeInfo()
            let outDims = typeInfo.shape.map { $0.intValue }
            let outData = try outTensor.tensorData() as Data
            let outFloats: [Float] = outData.withUnsafeBytes { rawPtr in
                let buffer = rawPtr.bindMemory(to: Float.self)
                return Array(buffer)
            }

            let outRgba = TensorIO.postprocessOutput(
                outputData: outFloats,
                dims: outDims,
                origWidth: origWidth,
                origHeight: origHeight
            )

            return InferenceResult(
                rgba: outRgba,
                modelFileName: fileName,
                delegate: cached.delegateLabel,
                inputWidth: targetW,
                inputHeight: targetH
            )
        }
    }

    private func getOrCreateSession(
        model: AiModel,
        fileName: String,
        useCoreML: Bool
    ) throws -> CachedSession {
        lock.lock()
        defer { lock.unlock() }

        let key = SessionKey(model: model, useCoreML: useCoreML)
        if let existing = sessionCache[key] {
            return existing
        }

        if env == nil {
            env = try ORTEnv(loggingLevel: .warning)
        }
        guard let ortEnv = env else {
            throw NSError(domain: "OnnxEngine", code: -3, userInfo: [NSLocalizedDescriptionKey: "Failed to create ORTEnv"])
        }

        let modelPath = try resolveModelPath(fileName: fileName)
        let session: ORTSession
        let delegateLabel: String

        if useCoreML {
            do {
                let opts = try ORTSessionOptions()
                try opts.setIntraOpNumThreads(4)
                try opts.setGraphOptimizationLevel(.all)
                let coreMLOpts = ORTCoreMLExecutionProviderOptions()
                try opts.appendCoreMLExecutionProvider(with: coreMLOpts)
                session = try ORTSession(env: ortEnv, modelPath: modelPath, sessionOptions: opts)
                delegateLabel = "Core ML + CPU"
            } catch {
                let cpuOpts = try createCpuOptions()
                session = try ORTSession(env: ortEnv, modelPath: modelPath, sessionOptions: cpuOpts)
                delegateLabel = "CPU (4T)"
            }
        } else {
            let cpuOpts = try createCpuOptions()
            session = try ORTSession(env: ortEnv, modelPath: modelPath, sessionOptions: cpuOpts)
            delegateLabel = "CPU (4T)"
        }

        let inNames = try session.inputNames()
        let outNames = try session.outputNames()
        let inputName = inNames.first ?? "generator_input:0"
        let outputName = outNames.first ?? "generator/G_MODEL/out_layer/Tanh:0"

        let cached = CachedSession(
            session: session,
            inputName: inputName,
            outputName: outputName,
            delegateLabel: delegateLabel
        )
        sessionCache[key] = cached
        return cached
    }

    private func createCpuOptions() throws -> ORTSessionOptions {
        let opts = try ORTSessionOptions()
        try opts.setIntraOpNumThreads(4)
        try opts.setGraphOptimizationLevel(.all)
        return opts
    }

    private func resolveModelPath(fileName: String) throws -> String {
        let ns = fileName as NSString
        let name = ns.deletingPathExtension
        let ext = ns.pathExtension
        if let path = Bundle.main.path(forResource: name, ofType: ext, inDirectory: "Models") {
            return path
        }
        if let path = Bundle.main.path(forResource: name, ofType: ext) {
            return path
        }
        throw NSError(domain: "OnnxEngine", code: -4, userInfo: [NSLocalizedDescriptionKey: "Model not found in bundle: \(fileName)"])
    }

    public func releaseSessions() {
        lock.lock()
        defer { lock.unlock() }
        sessionCache.removeAll()
    }
}

