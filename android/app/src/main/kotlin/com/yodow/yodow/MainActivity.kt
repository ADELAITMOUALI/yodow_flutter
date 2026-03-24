package com.yodow.yodow

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.os.Build
import android.content.ContentResolver
import android.content.ContentValues
import android.net.Uri
import android.os.Environment
import android.provider.MediaStore
import java.io.OutputStream
import android.util.Log

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.yodow.yodow/storage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            if (call.method == "getAndroidSdkVersion") {
                result.success(Build.VERSION.SDK_INT)
            } else if (call.method == "saveFileToDownloadsNative") {
                @Suppress("UNCHECKED_CAST")
                handleSaveNative(call.arguments as Map<String, Any>, result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun handleSaveNative(args: Map<String, Any>, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 29) {
            result.error("UNSUPPORTED_API", "MediaStore save requested on API < 29", null)
            return
        }
        
        val fileName = args["fileName"] as? String ?: run {
            result.error("INVALID_ARGUMENT", "Missing fileName", null)
            return
        }
        val bytes = args["bytes"] as? ByteArray ?: run {
            result.error("INVALID_ARGUMENT", "Missing bytes", null)
            return
        }

        val resolver: ContentResolver = contentResolver
        val baseName = fileName.substringBeforeLast(".", fileName)
        val extension = fileName.substringAfterLast(".", "")
        val mimeType = if (extension.isNotEmpty()) {
            getMimeTypeForExtension(extension) ?: "application/octet-stream"
        } else {
            "application/octet-stream"
        }

        var finalFileName = fileName
        var uri: Uri? = null
        var outputStream: OutputStream? = null
        var attempt = 0
        val maxAttempts = 100

        try {
            while (attempt < maxAttempts) {
                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, finalFileName)
                    put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                    // Crucial for Scoped Storage: Set the relative path
                    put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                }

                uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                if (uri != null) {
                    outputStream = resolver.openOutputStream(uri)
                    if (outputStream != null) {
                        outputStream.write(bytes)
                        // Success: return the content URI string
                        result.success(uri.toString())
                        return
                    }
                }

                // If we get here, there was a conflict or error, try with a suffix
                attempt++
                finalFileName = if (extension.isNotEmpty()) {
                    "${baseName}_$attempt.$extension"
                } else {
                    "${baseName}_$attempt"
                }
            }

            throw Exception("Failed to save file after $maxAttempts attempts")

        } catch (e: Exception) {
            Log.e("YoDowStorage", "Error saving file via MediaStore: ${e.message}", e)
            result.error("SAVE_ERROR", e.message ?: "Unknown I/O Error", e.stackTraceToString())
        } finally {
            try {
                outputStream?.close()
            } catch (e: Exception) {
                Log.e("YoDowStorage", "Error closing stream", e)
            }
        }
    }

    private fun getMimeTypeForExtension(extension: String): String? {
        return when (extension.lowercase()) {
            "mp4" -> "video/mp4"
            "webm" -> "video/webm"
            "m4a" -> "audio/mp4"
            "mp3" -> "audio/mpeg"
            "jpg", "jpeg" -> "image/jpeg"
            "png" -> "image/png"
            "gif" -> "image/gif"
            else -> null
        }
    }
}
