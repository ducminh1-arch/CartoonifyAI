package com.cartoonify.data

import android.content.Context
import android.graphics.Bitmap
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

data class CreationItem(
    val id: String,
    val fileName: String,
    val originalFileName: String,
    val styleId: String,
    val backgroundTemplate: String,
    val timestamp: Long
) {
    fun resultFile(context: Context): File = File(File(context.filesDir, "creations"), fileName)
    fun originalFile(context: Context): File = File(File(context.filesDir, "creations"), originalFileName)
}

class CreationsRepository(private val context: Context) {

    private val creationsDir: File
        get() = File(context.filesDir, "creations").apply { mkdirs() }

    private val indexFile: File
        get() = File(creationsDir, "index.json")

    suspend fun loadAll(): List<CreationItem> = withContext(Dispatchers.IO) {
        if (!indexFile.exists()) return@withContext emptyList()
        runCatching {
            val raw = indexFile.readText()
            val arr = JSONArray(raw)
            buildList {
                for (i in 0 until arr.length()) {
                    val obj = arr.getJSONObject(i)
                    add(
                        CreationItem(
                            id = obj.getString("id"),
                            fileName = obj.getString("fileName"),
                            originalFileName = obj.getString("originalFileName"),
                            styleId = obj.optString("styleId", "original"),
                            backgroundTemplate = obj.optString("backgroundTemplate", "none"),
                            timestamp = obj.optLong("timestamp", System.currentTimeMillis())
                        )
                    )
                }
            }
        }.getOrDefault(emptyList())
    }

    suspend fun saveCreation(
        resultBitmap: Bitmap,
        originalBitmap: Bitmap,
        styleId: String,
        backgroundTemplate: String
    ): CreationItem = withContext(Dispatchers.IO) {
        val now = System.currentTimeMillis()
        val id = "creation_$now"
        val resultName = "${id}_result.jpg"
        val origName = "${id}_orig.jpg"

        File(creationsDir, resultName).outputStream().use { out ->
            resultBitmap.compress(Bitmap.CompressFormat.JPEG, 92, out)
        }
        File(creationsDir, origName).outputStream().use { out ->
            originalBitmap.compress(Bitmap.CompressFormat.JPEG, 92, out)
        }

        val item = CreationItem(
            id = id,
            fileName = resultName,
            originalFileName = origName,
            styleId = styleId,
            backgroundTemplate = backgroundTemplate,
            timestamp = now
        )
        val existing = loadAll()
        val updated = listOf(item) + existing
        writeIndex(updated)
        item
    }

    suspend fun deleteCreation(id: String): List<CreationItem> = withContext(Dispatchers.IO) {
        val existing = loadAll()
        val target = existing.firstOrNull { it.id == id }
        target?.let {
            it.resultFile(context).delete()
            it.originalFile(context).delete()
        }
        val updated = existing.filterNot { it.id == id }
        writeIndex(updated)
        updated
    }

    private fun writeIndex(items: List<CreationItem>) {
        val arr = JSONArray()
        items.forEach { item ->
            arr.put(
                JSONObject().apply {
                    put("id", item.id)
                    put("fileName", item.fileName)
                    put("originalFileName", item.originalFileName)
                    put("styleId", item.styleId)
                    put("backgroundTemplate", item.backgroundTemplate)
                    put("timestamp", item.timestamp)
                }
            )
        }
        indexFile.writeText(arr.toString())
    }
}

