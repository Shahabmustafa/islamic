package com.noorvia.app

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    private var preview: TakbirPreview? = null
    private var beads: BeadSound? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val takbir = TakbirPreview(applicationContext)
        preview = takbir
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "noor/takbir_preview")
            .setMethodCallHandler(takbir)
        val bead = BeadSound(applicationContext)
        beads = bead
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "noor/bead_sound")
            .setMethodCallHandler(bead)
        // Used by lib/core/prayer_alarms.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "noor/prayer_alarms")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "save" -> {
                        PrayerAlarms.save(applicationContext, call.arguments as String)
                        result.success(null)
                    }
                    "voice" -> {
                        PrayerAlarms.setVoice(applicationContext, call.arguments as String)
                        result.success(null)
                    }
                    "status" -> result.success(PrayerAlarms.status(applicationContext))
                    "test" -> {
                        PrayerAlarms.test(
                            applicationContext,
                            call.argument<Number>("delayMs")!!.toLong(),
                            call.argument<String>("title")!!,
                            call.argument<String>("body")!!,
                        )
                        result.success(null)
                    }
                    "openSettings" -> result.success(openSettings(call.arguments as String))
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        preview?.stop()
        beads?.release()
        super.onDestroy()
    }

    private fun openSettings(page: String): Boolean {
        val pkg = Uri.parse("package:$packageName")
        val details = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg)
        val target = when {
            page == "notifications" && Build.VERSION.SDK_INT >= 26 ->
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
            page == "exact" && Build.VERSION.SDK_INT >= 31 ->
                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, pkg)
            page == "sound" -> Intent(Settings.ACTION_SOUND_SETTINGS)
            // Battery choices are on the app's own page, on every brand.
            else -> details
        }
        for (i in listOf(target, details)) {
            try {
                startActivity(i)
                return true
            } catch (_: ActivityNotFoundException) {
                // This phone has no such page; try the app's own one.
            }
        }
        return false
    }
}
