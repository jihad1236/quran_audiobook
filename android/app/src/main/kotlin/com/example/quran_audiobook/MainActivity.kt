package com.example.quran_audiobook

import android.Manifest
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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
