package com.example.eye_break

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        const val CHANNEL = "com.example.eye_break/service"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger, CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "startService" -> {
                    val intervalMinutes  = call.argument<Int>("intervalMinutes") ?: 20
                    val title            = call.argument<String>("notificationTitle") ?: "Eye Break"
                    @Suppress("UNCHECKED_CAST")
                    val bodies           = call.argument<List<String>>("notificationBodies") ?: emptyList()
                    val screenOffReset   = call.argument<Int>("screenOffResetSec") ?: 60

                    startEyeBreakService(intervalMinutes, title, bodies, screenOffReset)
                    result.success(null)
                }
                "stopService" -> {
                    stopEyeBreakService()
                    result.success(null)
                }
                "isServiceRunning" -> {
                    result.success(EyeBreakForegroundService.isRunning)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startEyeBreakService(
        intervalMinutes: Int,
        title: String,
        bodies: List<String>,
        screenOffResetSec: Int
    ) {
        val intent = Intent(this, EyeBreakForegroundService::class.java).apply {
            action = EyeBreakForegroundService.ACTION_START
            putExtra(EyeBreakForegroundService.EXTRA_INTERVAL_MINUTES, intervalMinutes)
            putExtra(EyeBreakForegroundService.EXTRA_NOTIFICATION_TITLE, title)
            putStringArrayListExtra(EyeBreakForegroundService.EXTRA_NOTIFICATION_BODIES, ArrayList(bodies))
            putExtra(EyeBreakForegroundService.EXTRA_SCREEN_OFF_RESET_SEC, screenOffResetSec)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private fun stopEyeBreakService() {
        val intent = Intent(this, EyeBreakForegroundService::class.java).apply {
            action = EyeBreakForegroundService.ACTION_STOP
        }
        startService(intent)
    }
}
