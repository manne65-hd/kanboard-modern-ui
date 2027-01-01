package io.github.manne65_hd.kanboardmodernui

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val repository = "https://github.com/manne65-hd/kanboard-modern-ui"
    private val documents = mapOf(
        "website" to "https://kanboard.org/",
        "upstream" to "https://github.com/kanboard/kanboard",
        "developer" to "https://github.com/manne65-hd",
        "source" to repository,
        "issues" to "$repository/issues",
        "apacheLicense" to "https://www.apache.org/licenses/LICENSE-2.0",
    ) + listOf("README", "ROADMAP", "PRIVACY").flatMap {
        listOf("$it.md", "$it.de.md")
    }.associateWith { "$repository/blob/main/$it" }

    @Suppress("DEPRECATION")
    private fun installedVersion(): Map<String, Any?> {
        val info = packageManager.getPackageInfo(packageName, 0)
        val code = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            info.versionCode.toLong()
        }
        return mapOf("version" to info.versionName, "build" to code)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kb_mui/documents")
            .setMethodCallHandler { call, result ->
                if (call.method == "version") {
                    result.success(installedVersion())
                    return@setMethodCallHandler
                }
                val url = documents[call.arguments as? String]
                if (call.method != "open" || url == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                    result.success(true)
                } catch (_: ActivityNotFoundException) {
                    result.success(false)
                } catch (_: SecurityException) {
                    result.success(false)
                }
            }
    }
}
