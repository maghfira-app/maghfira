package com.maghfira.app

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.Geocoder
import android.location.LocationManager
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import java.util.Locale
import android.provider.Settings
import androidx.core.content.ContextCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    private val powerChannel = "maghfira/power"
    private val systemChannel = "maghfira/system"
    private var pendingLocation: MethodChannel.Result? = null
    private var previewPlayer: MediaPlayer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, powerChannel).setMethodCallHandler { call, result ->
            when (call.method) {
                "isIgnoringBattery" -> result.success(isIgnoringBattery())
                "requestIgnoreBattery" -> { requestIgnoreBattery(); result.success(true) }
                "openBatterySettings" -> { openBatterySettings(); result.success(true) }
                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, systemChannel).setMethodCallHandler { call, result ->
            when (call.method) {
                "startKeepAlive" -> { startKeepAlive(); result.success(true) }
                "stopKeepAlive" -> { stopService(Intent(this, KeepAliveService::class.java)); result.success(true) }
                "hasLocationPermission" -> result.success(hasLocationPermission())
                "requestLocationPermission" -> {
                    if (hasLocationPermission()) result.success(true)
                    else {
                        pendingLocation = result
                        requestPermissions(
                            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION),
                            4512
                        )
                    }
                }
                "getLocation" -> result.success(readLocation())
                "reverseGeocode" -> {
                    val lat = call.argument<Double>("lat") ?: 0.0
                    val lon = call.argument<Double>("lon") ?: 0.0
                    result.success(reverseGeocode(lat, lon))
                }
                "canDrawOverlays" -> result.success(canDrawOverlays())
                "requestOverlayPermission" -> {
                    try {
                        startActivity(
                            Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName"))
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        )
                    } catch (_: Exception) {}
                    result.success(true)
                }
                "startOverlay" -> {
                    val items = call.argument<List<String>>("items") ?: emptyList()
                    val seconds = call.argument<Int>("seconds") ?: 120
                    if (!canDrawOverlays()) { result.success(false) } else {
                        val i = Intent(this, OverlayService::class.java)
                        i.putStringArrayListExtra("items", ArrayList(items))
                        i.putExtra("seconds", seconds)
                        startService(i)
                        result.success(true)
                    }
                }
                "stopOverlay" -> { stopService(Intent(this, OverlayService::class.java)); result.success(true) }
                "previewAdhan" -> {
                    val file = call.argument<String>("file") ?: ""
                    result.success(playPreview(file))
                }
                "stopPreview" -> { stopPreview(); result.success(true) }
                "versionCode" -> result.success(appVersionCode())
                "getFreshLocation" -> getFreshLocation(result)
                "openUrl" -> {
                    // فتح لينك في المتصفح بس. مفيش تنزيل ولا تثبيت من جوه التطبيق.
                    val url = call.argument<String>("url") ?: ""
                    result.success(openInBrowser(url))
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(code: Int, perms: Array<out String>, grants: IntArray) {
        super.onRequestPermissionsResult(code, perms, grants)
        if (code == 4512) {
            val ok = grants.isNotEmpty() && grants.any { it == PackageManager.PERMISSION_GRANTED }
            pendingLocation?.success(ok)
            pendingLocation = null
        }
    }

    /// رقم نسخة التطبيق المثبتة فعلًا على الجهاز.
    private fun appVersionCode(): Int = try {
        val info = packageManager.getPackageInfo(packageName, 0)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode.toInt()
        } else {
            @Suppress("DEPRECATION")
            info.versionCode
        }
    } catch (_: Exception) {
        0
    }

    /// تحديد واحد طازج من الجهاز. لو معرفناش نجيب تحديد جديد،
    /// بنرجع آخر تحديد معروف مع علامة fresh=false بدل ما نسكت.
    private fun getFreshLocation(result: MethodChannel.Result) {
        if (!hasLocationPermission()) {
            result.success(mapOf("granted" to false, "found" to false, "fresh" to false))
            return
        }
        val lm = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        var answered = false
        fun finish(loc: Location?, fresh: Boolean) {
            if (answered) return
            answered = true
            if (loc == null) {
                result.success(mapOf("granted" to true, "found" to false, "fresh" to false))
            } else {
                result.success(
                    mapOf(
                        "granted" to true,
                        "found" to true,
                        "fresh" to fresh,
                        "lat" to loc.latitude,
                        "lon" to loc.longitude,
                        "accuracy" to loc.accuracy.toDouble()
                    )
                )
            }
        }
        fun fallback() = finish(lastKnownLocation(lm), false)

        val provider = when {
            lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER) -> LocationManager.NETWORK_PROVIDER
            lm.isProviderEnabled(LocationManager.GPS_PROVIDER) -> LocationManager.GPS_PROVIDER
            else -> null
        }
        if (provider == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            fallback()
            return
        }
        try {
            lm.getCurrentLocation(provider, null, mainExecutor) { loc ->
                if (loc != null) finish(loc, true) else fallback()
            }
        } catch (_: Exception) {
            fallback()
            return
        }
        android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
            if (!answered) fallback()
        }, 15000)
    }

    private fun lastKnownLocation(lm: LocationManager): Location? {
        var best: Location? = null
        for (p in listOf(
            LocationManager.GPS_PROVIDER,
            LocationManager.NETWORK_PROVIDER,
            LocationManager.PASSIVE_PROVIDER
        )) {
            val l = try { lm.getLastKnownLocation(p) } catch (_: Exception) { null }
            if (l != null && (best == null || l.time > best!!.time)) best = l
        }
        return best
    }

    /// بيفتح اللينك في المتصفح، وخلاص.
    private fun openInBrowser(url: String): Boolean {
        if (!url.startsWith("https://")) return false
        return try {
            startActivity(
                Intent(Intent.ACTION_VIEW, Uri.parse(url))
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
            true
        } catch (_: Exception) {
            false
        }
    }

    /// تشغيل عيّنة من صوت الأذان المضمّن في res/raw.
    private fun playPreview(file: String): Boolean {
        stopPreview()
        return try {
            val id = resources.getIdentifier(file, "raw", packageName)
            if (id == 0) return false
            val mp = MediaPlayer.create(this, id) ?: return false
            mp.setOnCompletionListener { stopPreview() }
            mp.start()
            previewPlayer = mp
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun stopPreview() {
        try {
            previewPlayer?.stop()
            previewPlayer?.release()
        } catch (_: Exception) {}
        previewPlayer = null
    }

    override fun onDestroy() {
        stopPreview()
        super.onDestroy()
    }

    private fun hasLocationPermission(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED ||
            ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED

    private fun readLocation(): Map<String, Any?> {
        if (!hasLocationPermission()) return mapOf("granted" to false)
        try {
            val lm = getSystemService(Context.LOCATION_SERVICE) as LocationManager
            var best: Location? = null
            for (p in listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER, LocationManager.PASSIVE_PROVIDER)) {
                val l = try { lm.getLastKnownLocation(p) } catch (_: Exception) { null }
                if (l != null && (best == null || l.time > best!!.time)) best = l
            }
            if (best == null) return mapOf("granted" to true, "found" to false)
            return mapOf("granted" to true, "found" to true, "lat" to best!!.latitude, "lon" to best!!.longitude)
        } catch (_: Exception) {
            return mapOf("granted" to true, "found" to false)
        }
    }

    /// اسم المكان من الإحداثيات بالعربي (الحي/المدينة/المحافظة).
    private fun reverseGeocode(lat: Double, lon: Double): Map<String, Any?> {
        return try {
            val g = Geocoder(this, Locale("ar", "EG"))
            @Suppress("DEPRECATION")
            val list = g.getFromLocation(lat, lon, 1)
            if (list.isNullOrEmpty()) return mapOf("ok" to false)
            val a = list[0]
            mapOf(
                "ok" to true,
                "subLocality" to a.subLocality,
                "locality" to a.locality,
                "subAdminArea" to a.subAdminArea,
                "adminArea" to a.adminArea,
                "country" to a.countryName
            )
        } catch (_: Exception) {
            mapOf("ok" to false)
        }
    }

    private fun startKeepAlive() {
        val i = Intent(this, KeepAliveService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
    }

    private fun canDrawOverlays(): Boolean =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) Settings.canDrawOverlays(this) else true

    private fun isIgnoringBattery(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    private fun requestIgnoreBattery() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        try {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
            intent.data = Uri.parse("package:$packageName")
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
        } catch (_: Exception) { openBatterySettings() }
    }

    private fun openBatterySettings() {
        try {
            startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        } catch (_: Exception) {}
    }
}
