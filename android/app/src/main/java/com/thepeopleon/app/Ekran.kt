// by-code yuEZ
package com.thepeopleon.app

import android.annotation.SuppressLint
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.View
import android.webkit.*
import android.widget.Button
import android.widget.Toast
import android.window.OnBackInvokedDispatcher
import androidx.core.content.FileProvider
import androidx.core.view.ViewCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import kotlin.concurrent.thread

class Ekran : Activity() {
    private val adres = Uri.parse(BuildConfig.ADRES)
    private lateinit var web: WebView
    private lateinit var kopuk: View
    private var dosyaSonucu: ValueCallback<Array<Uri>>? = null
    private var ust = 0
    private var alt = 0

    override fun onCreate(durum: Bundle?) {
        super.onCreate(durum)
        WindowCompat.setDecorFitsSystemWindows(window, false)
        setContentView(R.layout.ekran)
        web = findViewById(R.id.web)
        kopuk = findViewById(R.id.kopuk)
        findViewById<Button>(R.id.tekrar).setOnClickListener { ac() }
        web.setBackgroundColor(getColor(R.color.gece))
        web.overScrollMode = View.OVER_SCROLL_NEVER
        web.settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            allowFileAccess = false
            allowContentAccess = false
            textZoom = 100
            userAgentString += " PeopleOnUygulama/1"
        }
        web.webViewClient = Gezgin()
        web.webChromeClient = Secici()

        // Çentik ve alt çubuk payları sayfaya bildirilir, klavye açılınca sayfa kısalır
        ViewCompat.setOnApplyWindowInsetsListener(findViewById(R.id.kok)) { v, i ->
            val cubuk = i.getInsets(WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.displayCutout())
            val klavye = i.getInsets(WindowInsetsCompat.Type.ime()).bottom
            v.setPadding(cubuk.left, 0, cubuk.right, klavye)
            val oran = resources.displayMetrics.density
            ust = (cubuk.top / oran).toInt()
            alt = if (klavye > 0) 0 else (cubuk.bottom / oran).toInt()
            paylar()
            WindowInsetsCompat.CONSUMED
        }
        if (Build.VERSION.SDK_INT >= 33) onBackInvokedDispatcher.registerOnBackInvokedCallback(OnBackInvokedDispatcher.PRIORITY_DEFAULT) { geri() }
        if (durum == null || web.restoreState(durum) == null) ac()
    }

    private fun ac() {
        kopuk.visibility = View.GONE
        web.visibility = View.VISIBLE
        web.loadUrl(adres.toString())
    }

    private fun paylar() = web.evaluateJavascript("(s=>{s.setProperty('--us','${ust}px');s.setProperty('--as','${alt}px')})(document.documentElement.style)", null)

    private fun geri() { if (web.canGoBack()) web.goBack() else finish() }

    @Deprecated("Android 12 ve öncesi")
    @SuppressLint("GestureBackNavigation")
    override fun onBackPressed() = geri()

    override fun onSaveInstanceState(durum: Bundle) { super.onSaveInstanceState(durum); web.saveState(durum) }

    override fun onPause() { super.onPause(); CookieManager.getInstance().flush() }

    override fun onDestroy() { web.destroy(); super.onDestroy() }

    override fun onActivityResult(istek: Int, sonuc: Int, veri: Intent?) {
        super.onActivityResult(istek, sonuc, veri)
        if (istek != DOSYA) return
        dosyaSonucu?.onReceiveValue(veri?.data?.takeIf { sonuc == RESULT_OK }?.let { arrayOf(it) })
        dosyaSonucu = null
    }

    private fun baslat(niyet: Intent) = try { startActivity(niyet) } catch (e: ActivityNotFoundException) { uyar() }
    private fun uyar() = Toast.makeText(this, R.string.acilamadi, Toast.LENGTH_LONG).show()

    // Belge oturumla indirilir, telefondaki uygun uygulamada açılır
    private fun belgeAc(url: String) = thread {
        val yer = try {
            val b = URL(url).openConnection() as HttpURLConnection
            b.connectTimeout = 15000
            b.readTimeout = 60000
            b.setRequestProperty("Cookie", CookieManager.getInstance().getCookie(url))
            if (b.responseCode != 200) null else {
                val tur = b.contentType?.substringBefore(';') ?: "application/octet-stream"
                val ad = File(URLUtil.guessFileName(url, b.getHeaderField("Content-Disposition"), tur)).name
                val dosya = File(File(cacheDir, "belge").apply { mkdirs() }, ad)
                b.inputStream.use { g -> dosya.outputStream().use { g.copyTo(it) } }
                FileProvider.getUriForFile(this, "$packageName.belge", dosya) to tur
            }
        } catch (e: java.io.IOException) { null }
        runOnUiThread {
            if (isFinishing) return@runOnUiThread
            if (yer == null) uyar() else baslat(Intent(Intent.ACTION_VIEW).setDataAndType(yer.first, yer.second).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
        }
    }

    private inner class Gezgin : WebViewClient() {
        override fun shouldOverrideUrlLoading(v: WebView, istek: WebResourceRequest): Boolean {
            val u = istek.url
            if (!istek.isForMainFrame) return false
            if (u.host == adres.host && u.path == adres.path) return false
            if (u.host == adres.host && u.path?.startsWith("/panel/api/") == true) belgeAc(u.toString())
            else baslat(Intent(Intent.ACTION_VIEW, u))
            return true
        }

        override fun onPageCommitVisible(v: WebView, url: String) { paylar() }
        override fun onPageFinished(v: WebView, url: String) { paylar() }

        override fun onReceivedError(v: WebView, istek: WebResourceRequest, hata: WebResourceError) {
            if (!istek.isForMainFrame) return
            web.visibility = View.INVISIBLE
            kopuk.visibility = View.VISIBLE
        }

        override fun onRenderProcessGone(v: WebView, ne: RenderProcessGoneDetail): Boolean { recreate(); return true }
    }

    private inner class Secici : WebChromeClient() {
        override fun onShowFileChooser(v: WebView, sonuc: ValueCallback<Array<Uri>>, ayar: FileChooserParams): Boolean {
            dosyaSonucu?.onReceiveValue(null)
            dosyaSonucu = sonuc
            val sec = Intent(Intent.ACTION_GET_CONTENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*").putExtra(Intent.EXTRA_MIME_TYPES, TURLER)
            return try { startActivityForResult(sec, DOSYA); true } catch (e: ActivityNotFoundException) { dosyaSonucu = null; uyar(); false }
        }
    }

    private companion object {
        const val DOSYA = 1
        val TURLER = arrayOf("application/pdf", "image/jpeg", "image/png", "application/msword", "application/vnd.openxmlformats-officedocument.wordprocessingml.document")
    }
}
