package de.eyev.gazeinteractive.example

import android.os.Build
import android.util.DisplayMetrics
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Physical display facts for the eye tracker (see EapGazeSource): pixels of the whole display in the current rotation,
        // the density (= Flutter's devicePixelRatio) and the real dots per inch.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "de.eyev.gazeinteractive.example/display").setMethodCallHandler { call, result ->
            if (call.method != "getDisplayMetrics") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val metrics: DisplayMetrics = resources.displayMetrics
            // maximumWindowMetrics needs API 30; below that the real display size comes from the (deprecated) getRealMetrics.
            val (width, height) = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val bounds = windowManager.maximumWindowMetrics.bounds
                bounds.width() to bounds.height()
            } else {
                val real = DisplayMetrics()
                @Suppress("DEPRECATION")
                windowManager.defaultDisplay.getRealMetrics(real)
                real.widthPixels to real.heightPixels
            }
            result.success(
                mapOf(
                    "widthPixels" to width,
                    "heightPixels" to height,
                    "density" to metrics.density.toDouble(),
                    "xdpi" to metrics.xdpi.toDouble(),
                    "ydpi" to metrics.ydpi.toDouble(),
                ),
            )
        }
    }
}
