// by-code yuEZ
package com.thepeopleon.app

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Telefonun e-posta uygulamasını açar
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "peopleon").setMethodCallHandler { cagri, sonuc ->
            // Telefonda yüz tanıma donanımı var mı
            if (cagri.method == "yuz") return@setMethodCallHandler sonuc.success(packageManager.hasSystemFeature("android.hardware.biometrics.face"))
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
