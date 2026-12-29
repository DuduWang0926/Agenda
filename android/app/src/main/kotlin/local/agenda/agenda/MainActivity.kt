package local.agenda.agenda

import android.Manifest
import android.app.Activity
import android.app.NotificationManager
import android.content.Intent
import android.os.Build
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray

class MainActivity : FlutterActivity() {
    private data class DocumentRequest(val text: String?, val result: MethodChannel.Result, val binary: Boolean)
    private var document: DocumentRequest? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "agenda/android")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "schedule" -> {
                        val manager = getSystemService(NotificationManager::class.java)
                        if (Build.VERSION.SDK_INT >= 33 && !manager.areNotificationsEnabled()
                            && call.argument<Boolean>("request") == true) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 702)
                        }
                        val items = call.argument<List<Map<String, Any>>>("items").orEmpty()
                        ReminderReceiver.update(this, JSONArray(items))
                        result.success(manager.areNotificationsEnabled())
                    }
                    "save", "open", "saveAttachment", "openAttachment" -> {
                        if (document != null) {
                            result.error("busy", "已有文件操作进行中", null)
                            return@setMethodCallHandler
                        }
                        val save = call.method.startsWith("save")
                        val binary = call.method.endsWith("Attachment")
                        document = DocumentRequest(if (save) call.argument<String>("text")!! else null, result, binary)
                        try {
                            val action = if (save) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT
                            startActivityForResult(Intent(action).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                if (save) {
                                    val name = call.argument<String>("name")!!
                                    type = if (name.endsWith(".ics")) "text/calendar" else "application/octet-stream"
                                    putExtra(Intent.EXTRA_TITLE, name)
                                } else {
                                    // Providers often report custom backup extensions as binary files.
                                    type = "*/*"
                                }
                            }, 701)
                        } catch (e: Exception) {
                            document = null
                            result.error(call.method, e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Flutter plugin activity results")
    override fun onActivityResult(code: Int, status: Int, data: Intent?) {
        if (code != 701) {
            super.onActivityResult(code, status, data)
            return
        }
        val (text, result, binary) = document ?: return
        document = null
        val uri = data?.data
        if (status != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        Thread {
            try {
                val name = contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                    ?.use { if (it.moveToFirst()) it.getString(0) else null } ?: uri.lastPathSegment ?: "文件"
                if (binary) {
                    val bytes = text?.let { android.util.Base64.decode(it, android.util.Base64.NO_WRAP) }
                    if (bytes != null) {
                        checkNotNull(contentResolver.openOutputStream(uri, "wt")).use { it.write(bytes) }
                    }
                    val content = checkNotNull(contentResolver.openInputStream(uri)).use { input ->
                        val output = java.io.ByteArrayOutputStream()
                        val buffer = ByteArray(16384)
                        while (true) {
                            val n = input.read(buffer)
                            if (n < 0) break
                            if (output.size() + n > 8388608) {
                                result.error("size", "附件不能超过 8 MB", null)
                                return@Thread
                            }
                            output.write(buffer, 0, n)
                        }
                        output.toByteArray()
                    }
                    if (bytes == null) result.success(mapOf("name" to name, "bytes" to content))
                    else {
                        check(bytes.contentEquals(content))
                        result.success(name)
                    }
                    return@Thread
                }
                if (text != null) {
                    checkNotNull(contentResolver.openOutputStream(uri, "wt")).bufferedWriter().use { it.write(text) }
                }
                val data = checkNotNull(contentResolver.openInputStream(uri)).bufferedReader().use { it.readText() }
                if (text == null) {
                    result.success(mapOf("name" to name, "source" to uri.toString(), "data" to data))
                } else {
                    check(data == text)
                    result.success(name)
                }
            } catch (e: Exception) {
                result.error(if (text == null) "open" else "save", e.message, null)
            }
        }.start()
    }
}
