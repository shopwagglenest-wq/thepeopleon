// by-code yuEZ
package com.thepeopleon.app

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Telefonun e-posta uygulamasını açar
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "peopleon").setMethodCallHandler { cagri, sonuc ->
            if (cagri.method != "posta") return@setMethodCallHandler sonuc.notImplemented()
            try {
                startActivity(Intent.makeMainSelectorActivity(Intent.ACTION_MAIN, Intent.CATEGORY_APP_EMAIL).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                sonuc.success(true)
            } catch (e: Exception) {
                sonuc.success(false)
            }
        }
    }
}
