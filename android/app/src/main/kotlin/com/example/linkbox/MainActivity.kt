package com.example.linkbox

import android.Manifest
import android.content.ContentUris
import android.content.ContentValues
import android.content.pm.PackageManager
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.io.File

class MainActivity : FlutterActivity() {
    private val storageRequest = 4921
    private var pendingWrite: MethodChannel.Result? = null

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != storageRequest) return
        val result = pendingWrite ?: return
        pendingWrite = null
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            result.success(null) // Retry on the background queue after permission is granted.
        } else {
            result.error("files", "Storage permission denied", null)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "linkbox/files", StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "saveText" -> {
                        val name = requireNotNull(call.argument<String>("name"))
                        val text = requireNotNull(call.argument<String>("content"))
                        require(name == File(name).name && (name.endsWith(".json") || name.endsWith(".html")))
                        val permission = Manifest.permission.WRITE_EXTERNAL_STORAGE
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
                            checkSelfPermission(permission) != PackageManager.PERMISSION_GRANTED
                        ) {
                            runOnUiThread {
                                if (pendingWrite != null || isFinishing || isDestroyed) {
                                    result.error("files", "Storage unavailable", null)
                                } else {
                                    pendingWrite = result
                                    requestPermissions(arrayOf(permission), storageRequest)
                                }
                            }
                        } else {
                            result.success(saveText(name, text))
                        }
                    }
                    "listBackups" -> result.success(listBackups())
                    "readText" -> {
                        val uri = android.net.Uri.parse(requireNotNull(call.argument<String>("uri")))
                        require(uri.scheme == "content")
                        result.success(contentResolver.openInputStream(uri)?.bufferedReader()?.use { it.readText() })
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("files", "File operation failed", null)
            }
        }
    }

    private fun saveText(name: String, text: String): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return saveLegacy(name, text)
        }
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, name)
            put(MediaStore.Downloads.MIME_TYPE, if (name.endsWith(".json")) "application/json" else "text/html")
            put(MediaStore.Downloads.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/Linkly")
            put(MediaStore.Downloads.IS_PENDING, 1)
        }
        val uri = checkNotNull(contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values))
        try {
            checkNotNull(contentResolver.openOutputStream(uri)).bufferedWriter().use { it.write(text) }
            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            check(contentResolver.update(uri, values, null, null) == 1)
        } catch (e: Exception) {
            contentResolver.delete(uri, null, null)
            throw e
        }
        return contentResolver.query(uri, arrayOf(MediaStore.Downloads.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else name } ?: name
    }

    private fun saveLegacy(name: String, text: String): String {
        val dir = File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS), "Linkly")
        check(dir.mkdirs() || dir.isDirectory)
        var file = File(dir, name)
        var index = 1
        while (!file.createNewFile()) {
            file = File(dir, "${name.substringBeforeLast('.')} (${index++}).${name.substringAfterLast('.')}")
        }
        try {
            file.writeText(text)
        } catch (e: Exception) {
            file.delete()
            throw e
        }
        return file.name
    }

    /**
     * Backups in Download/Linkly (or the old Download/Linkbox) that this install of the app wrote.
     * (After a reinstall Android hides older files; the user picks them.)
     */
    private fun listBackups(): List<Map<String, Any>> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return emptyList()
        val collection = MediaStore.Downloads.EXTERNAL_CONTENT_URI
        val projection = arrayOf(
            MediaStore.Downloads._ID,
            MediaStore.Downloads.DISPLAY_NAME,
            MediaStore.Downloads.SIZE,
            MediaStore.Downloads.DATE_MODIFIED,
        )
        // Also finds backups made before the app was renamed from Linkbox.
        val where = "(${MediaStore.Downloads.RELATIVE_PATH} LIKE ? OR " +
            "${MediaStore.Downloads.RELATIVE_PATH} LIKE ?) AND " +
            "(${MediaStore.Downloads.DISPLAY_NAME} LIKE ? OR " +
            "${MediaStore.Downloads.DISPLAY_NAME} LIKE ?)"
        val args = arrayOf(
            "Download/Linkly%", "Download/Linkbox%",
            "linkly-backup-%.json", "linkbox-backup-%.json",
        )
        val out = mutableListOf<Map<String, Any>>()
        contentResolver.query(
            collection, projection, where, args,
            "${MediaStore.Downloads.DATE_MODIFIED} DESC",
        )?.use { c ->
            while (c.moveToNext()) {
                out.add(
                    mapOf(
                        "uri" to ContentUris.withAppendedId(collection, c.getLong(0)).toString(),
                        "name" to c.getString(1),
                        "size" to c.getLong(2),
                        "modified" to c.getLong(3) * 1000,
                    )
                )
            }
        }
        return out
    }
}
