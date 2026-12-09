package com.cartoonify.inference

import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import android.content.Context
import android.util.Log
import com.cartoonify.core.AiModel
import com.cartoonify.core.TensorIO
import com.cartoonify.core.TensorLayout
import java.io.File
import java.nio.FloatBuffer
import java.util.concurrent.ConcurrentHashMap

data class InferenceResult(
    val rgba: ByteArray,
    val modelFileName: String,
    val delegate: String,
    val inputWidth: Int,
    val inputHeight: Int
)

class OnnxInferenceEngine(private val context: Context) {

    private data class SessionKey(val model: AiModel, val useNnapi: Boolean)

    private data class CachedSession(
        val session: OrtSession,
        val inputName: String,
        val outputName: String,
        val delegateLabel: String
    )

    private val env: OrtEnvironment by lazy { OrtEnvironment.getEnvironment() }
    private val sessionCache = ConcurrentHashMap<SessionKey, CachedSession>()
    private val lock = Any()

    fun runInference(
        rgba: ByteArray,
        width: Int,
        height: Int,
        model: AiModel,
        useNnapi: Boolean = false,
        onProgress: ((String, Int) -> Unit)? = null
    ): InferenceResult {
        val fileName = model.fileName
            ?: throw IllegalArgumentException("Style does not use an ONNX model")

        onProgress?.invoke("Loading $fileName...", 25)
        val cached = getOrCreateSession(model, fileName, useNnapi)

        val (aspectW, aspectH) = TensorIO.computeAspectPreservingSize(width, height, 512, 8)

        onProgress?.invoke("Running neural network ($aspectW×$aspectH)...", 55)
        return try {
            runWithShape(cached, rgba, width, height, aspectW, aspectH, fileName)
        } catch (e: Exception) {
            Log.w(TAG, "Inference failed at ${aspectW}x${aspectH} (${cached.delegateLabel}): ${e.message}")
            if (aspectW != 512 || aspectH != 512) {
                Log.i(TAG, "Retrying at 512x512 fallback shape")
                onProgress?.invoke("Retrying at 512×512...", 65)
                try {
                    runWithShape(cached, rgba, width, height, 512, 512, fileName)
                } catch (retryErr: Exception) {
                    if (useNnapi) {
                        Log.w(TAG, "NNAPI failed, falling back to CPU: ${retryErr.message}")
                        val cpuCached = getOrCreateSession(model, fileName, useNnapi = false)
                        runWithShape(cpuCached, rgba, width, height, aspectW, aspectH, fileName)
                    } else {
                        throw retryErr
                    }
                }
            } else if (useNnapi) {
                val cpuCached = getOrCreateSession(model, fileName, useNnapi = false)
                runWithShape(cpuCached, rgba, width, height, 512, 512, fileName)
            } else {
                throw e
            }
        }
    }

    private fun runWithShape(
        cached: CachedSession,
        rgba: ByteArray,
        origWidth: Int,
        origHeight: Int,
        targetW: Int,
        targetH: Int,
        fileName: String
    ): InferenceResult {
        val preprocessed = TensorIO.preprocessImage(
            rgba = rgba,
            width = origWidth,
            height = origHeight,
            targetWidth = targetW,
            targetHeight = targetH,
            layout = TensorLayout.NHWC
        )
        val longDims = longArrayOf(
            preprocessed.dims[0].toLong(),
            preprocessed.dims[1].toLong(),
            preprocessed.dims[2].toLong(),
            preprocessed.dims[3].toLong()
        )

        OnnxTensor.createTensor(env, FloatBuffer.wrap(preprocessed.data), longDims).use { inputTensor ->
            cached.session.run(mapOf(cached.inputName to inputTensor)).use { results ->
                val outValue = results.get(cached.outputName).orElse(results.get(0))
                val outTensor = outValue as? OnnxTensor
                    ?: throw IllegalStateException("Expected OnnxTensor output for ${cached.outputName}")
                val shape = outTensor.info.shape.map { it.toInt() }.toIntArray()
                val fb = outTensor.floatBuffer
                val outFloats = FloatArray(fb.remaining())
                fb.get(outFloats)
                val outRgba = TensorIO.postprocessOutput(outFloats, shape, origWidth, origHeight)
                return InferenceResult(
                    rgba = outRgba,
                    modelFileName = fileName,
                    delegate = cached.delegateLabel,
                    inputWidth = targetW,
                    inputHeight = targetH
                )
            }
        }
    }

    private fun getOrCreateSession(
        model: AiModel,
        fileName: String,
        useNnapi: Boolean
    ): CachedSession {
        val key = SessionKey(model, useNnapi)
        sessionCache[key]?.let { return it }

        synchronized(lock) {
            sessionCache[key]?.let { return it }
            val modelFile = ensureModelInCache(fileName)

            val (session, delegateLabel) = if (useNnapi) {
                try {
                    val opts = OrtSession.SessionOptions().apply {
                        setIntraOpNumThreads(4)
                        setOptimizationLevel(OrtSession.SessionOptions.OptLevel.ALL_OPT)
                        addNnapi()
                    }
                    env.createSession(modelFile.absolutePath, opts) to "NNAPI + CPU"
                } catch (e: Exception) {
                    Log.w(TAG, "NNAPI init failed, using CPU (4 threads): ${e.message}")
                    createCpuSession(modelFile) to "CPU (XNNPACK, 4T)"
                }
            } else {
                createCpuSession(modelFile) to "CPU (XNNPACK, 4T)"
            }

            val inputName = session.inputNames.firstOrNull() ?: "generator_input:0"
            val outputName = session.outputNames.firstOrNull() ?: "generator/G_MODEL/out_layer/Tanh:0"
            Log.i(TAG, "Loaded $fileName [$delegateLabel] in=$inputName out=$outputName")

            val cached = CachedSession(session, inputName, outputName, delegateLabel)
            sessionCache[key] = cached
            return cached
        }
    }

    private fun createCpuSession(modelFile: File): OrtSession {
        val opts = OrtSession.SessionOptions().apply {
            setIntraOpNumThreads(4)
            setOptimizationLevel(OrtSession.SessionOptions.OptLevel.ALL_OPT)
        }
        return env.createSession(modelFile.absolutePath, opts)
    }

    private fun ensureModelInCache(fileName: String): File {
        val dir = File(context.cacheDir, "models").apply { mkdirs() }
        val outFile = File(dir, fileName)
        if (!outFile.exists() || outFile.length() == 0L) {
            context.assets.open("models/$fileName").use { input ->
                outFile.outputStream().use { output ->
                    input.copyTo(output)
                }
            }
        }
        return outFile
    }

    fun releaseSessions() {
        synchronized(lock) {
            sessionCache.values.forEach { cached ->
                runCatching { cached.session.close() }
            }
            sessionCache.clear()
            Log.i(TAG, "Released all ONNX Runtime sessions")
        }
    }

    companion object {
        private const val TAG = "OnnxInferenceEngine"
    }
}

