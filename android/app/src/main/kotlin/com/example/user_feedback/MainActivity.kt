package com.example.user_feedback

import android.content.ContentValues
import android.content.Context
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayInputStream
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.IOException
import java.io.InputStream

/**
 * Hosts the MediaStore bridge that writes feedback media and CSV exports into
 * the public Downloads/UserFeedback directory.
 */
class MainActivity : FlutterFragmentActivity() {
    private val channelName = "com.example.user_feedback/storage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "saveFile") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val fileName = call.argument<String>("fileName")
                val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                val subfolder = (call.argument<String>("subfolder") ?: "")
                    .trim('/')
                    .ifBlank { "Files" }
                val sourcePath = call.argument<String>("sourcePath")
                val bytes = call.argument<ByteArray>("bytes")

                if (fileName.isNullOrBlank() || (sourcePath == null && bytes == null)) {
                    result.error(
                        "INVALID_ARGS",
                        "A file name and either sourcePath or bytes are required.",
                        null
                    )
                    return@setMethodCallHandler
                }

                // File I/O can be slow for videos; keep it off the UI thread.
                Thread {
                    try {
                        val saved = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                            saveWithMediaStore(
                                fileName = fileName,
                                mimeType = mimeType,
                                subfolder = subfolder,
                                sourcePath = sourcePath,
                                bytes = bytes
                            )
                        } else {
                            saveToLegacyDownloads(
                                fileName = fileName,
                                mimeType = mimeType,
                                subfolder = subfolder,
                                sourcePath = sourcePath,
                                bytes = bytes
                            )
                        }
                        runOnUiThread { result.success(saved) }
                    } catch (error: SecurityException) {
                        runOnUiThread {
                            result.error(
                                "PERMISSION_DENIED",
                                "Storage permission is required to save to Downloads.",
                                error.message
                            )
                        }
                    } catch (error: Exception) {
                        runOnUiThread {
                            result.error(
                                "SAVE_FAILED",
                                error.message ?: "The file could not be saved.",
                                null
                            )
                        }
                    }
                }.start()
            }
    }

    private fun saveWithMediaStore(
        fileName: String,
        mimeType: String,
        subfolder: String,
        sourcePath: String?,
        bytes: ByteArray?
    ): Map<String, String> {
        val relativePath = "${Environment.DIRECTORY_DOWNLOADS}/UserFeedback/$subfolder"
        val collection = MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, fileName)
            put(MediaStore.Downloads.MIME_TYPE, mimeType)
            put(MediaStore.Downloads.RELATIVE_PATH, relativePath)
            put(MediaStore.Downloads.IS_PENDING, 1)
        }

        val uri = contentResolver.insert(collection, values)
            ?: throw IOException("MediaStore rejected the new file.")

        try {
            openInputStream(sourcePath, bytes).use { input ->
                contentResolver.openOutputStream(uri)?.use { output ->
                    input.copyTo(output)
                } ?: throw IOException("Could not open the MediaStore output stream.")
            }

            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            contentResolver.update(uri, values, null, null)

            val displayName = queryDisplayName(uri) ?: fileName
            return mapOf(
                "uri" to uri.toString(),
                "relativePath" to "$relativePath/$displayName",
                "fileName" to displayName
            )
        } catch (error: Exception) {
            // Never leave a half-written pending entry behind.
            runCatching { contentResolver.delete(uri, null, null) }
            throw error
        }
    }

    private fun queryDisplayName(uri: Uri): String? {
        contentResolver.query(
            uri,
            arrayOf(MediaStore.Downloads.DISPLAY_NAME),
            null,
            null,
            null
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                val index = cursor.getColumnIndex(MediaStore.Downloads.DISPLAY_NAME)
                if (index >= 0) return cursor.getString(index)
            }
        }
        return null
    }

    @Suppress("DEPRECATION")
    private fun saveToLegacyDownloads(
        fileName: String,
        mimeType: String,
        subfolder: String,
        sourcePath: String?,
        bytes: ByteArray?
    ): Map<String, String> {
        val downloads = Environment.getExternalStoragePublicDirectory(
            Environment.DIRECTORY_DOWNLOADS
        )
        val folder = File(downloads, "UserFeedback/$subfolder")
        if (!folder.exists() && !folder.mkdirs()) {
            throw IOException("Could not create the Downloads folder.")
        }

        var target = File(folder, fileName)
        if (target.exists()) {
            val extension = target.extension
            val base = target.nameWithoutExtension
            var index = 1
            while (target.exists()) {
                val suffix = if (extension.isEmpty()) "" else ".$extension"
                target = File(folder, "${base}_$index$suffix")
                index += 1
            }
        }

        openInputStream(sourcePath, bytes).use { input ->
            FileOutputStream(target).use { output ->
                input.copyTo(output)
            }
        }

        MediaScannerConnection.scanFile(
            this,
            arrayOf(target.absolutePath),
            arrayOf(mimeType),
            null
        )

        return mapOf(
            "uri" to Uri.fromFile(target).toString(),
            "relativePath" to target.absolutePath,
            "fileName" to target.name
        )
    }

    private fun openInputStream(sourcePath: String?, bytes: ByteArray?): InputStream {
        if (sourcePath != null) {
            return FileInputStream(File(sourcePath))
        }
        if (bytes != null) {
            return ByteArrayInputStream(bytes)
        }
        throw IOException("No file content supplied.")
    }
}
