package io.github.manne65_hd.kanboardmodernui

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kb_mui/documents")
            .setMethodCallHandler { call, result ->
                val file = call.arguments as? String
                if (call.method != "open" || file !in setOf(
                        "README.md", "README.de.md", "ROADMAP.md", "ROADMAP.de.md"
                    )
                ) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val url = "https://github.com/manne65-hd/kanboard-modern-ui/blob/main/$file"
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
