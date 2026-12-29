package com.jihad.quranaudiobook

import android.Manifest
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.GeomagneticField
import android.net.Uri
import android.os.Build
import android.provider.Settings
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// AudioServiceActivity shares its engine with the playback service.
class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        configureCompass(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "quran_audiobook/azan")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "schedule" -> {
                        AzanScheduler.save(this, call.arguments as String)
                        result.success(null)
                    }
                    "cancel" -> {
                        AzanScheduler.clear(this)
                        stopService(Intent(this, AzanService::class.java))
                        result.success(null)
                    }
                    "canScheduleExact" -> result.success(AzanScheduler.canScheduleExact(this))
                    "canNotify" -> result.success(
                        getSystemService(NotificationManager::class.java).areNotificationsEnabled(),
                    )
                    "requestPermissions" -> {
                        requestAzanPermissions()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun configureCompass(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "quran_audiobook/compass")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Degrees to add to a magnetic heading to get a true one.
                    "declination" -> result.success(
                        GeomagneticField(
                            call.argument<Double>("lat")!!.toFloat(),
                            call.argument<Double>("lng")!!.toFloat(),
                            0f,
                            System.currentTimeMillis(),
                        ).declination.toDouble(),
                    )
                    else -> result.notImplemented()
                }
            }
    }

    private fun requestAzanPermissions() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            // The alarm screen opens once this is answered; opening it now
            // would swallow the prompt.
            requestPermissions(
                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                NOTIFICATION_REQUEST,
            )
        } else {
            requestExactAlarms()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIFICATION_REQUEST) requestExactAlarms()
    }

    private fun requestExactAlarms() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            !AzanScheduler.canScheduleExact(this)
        ) {
            startActivity(
                Intent(
                    Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                    Uri.parse("package:$packageName"),
                ),
            )
        }
    }

    private companion object {
        const val NOTIFICATION_REQUEST = 4202
    }
}
