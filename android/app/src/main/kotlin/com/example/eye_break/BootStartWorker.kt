package com.example.eye_break

import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import androidx.work.Worker
import androidx.work.WorkerParameters

class BootStartWorker(
    private val context: Context,
    params: WorkerParameters
) : Worker(context, params) {

    override fun doWork(): Result {
        Log.d("EyeBreak", "BootStartWorker: starting service")

        val intervalMinutes = inputData.getInt("intervalMinutes", 20)
        val screenOffResetSec = inputData.getInt("screenOffResetSec", 60)

        // Читаем тексты уведомлений из SharedPreferences
        val prefs = context.getSharedPreferences(
            "FlutterSharedPreferences", Context.MODE_PRIVATE)
        val title = prefs.getString("flutter.notification_title", "Eye Break") ?: "Eye Break"

        val serviceIntent = Intent(context, EyeBreakForegroundService::class.java).apply {
            action = EyeBreakForegroundService.ACTION_START
            putExtra(EyeBreakForegroundService.EXTRA_INTERVAL_MINUTES, intervalMinutes)
            putExtra(EyeBreakForegroundService.EXTRA_NOTIFICATION_TITLE, title)
            putExtra(EyeBreakForegroundService.EXTRA_SCREEN_OFF_RESET_SEC, screenOffResetSec)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(serviceIntent)
        } else {
            context.startService(serviceIntent)
        }

        Log.d("EyeBreak", "BootStartWorker: service started OK")
        return Result.success()
    }
}
