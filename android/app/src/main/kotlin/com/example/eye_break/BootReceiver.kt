package com.example.eye_break

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.workDataOf

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return

        Log.d("EyeBreak", "BootReceiver: device booted")

        val prefs = context.getSharedPreferences(
            "FlutterSharedPreferences", Context.MODE_PRIVATE)

        val autostart = prefs.getBoolean("flutter.autostart", false)
        Log.d("EyeBreak", "autostart=$autostart")
        if (!autostart) return

        // Flutter может хранить числа как Long — читаем безопасно
        val intervalMinutes = safeGetInt(prefs, "flutter.interval_minutes", 20)
        val screenOffResetSec = safeGetInt(prefs, "flutter.screen_off_reset_sec", 60)

        Log.d("EyeBreak", "interval=$intervalMinutes screenOffReset=$screenOffResetSec")

        val data = workDataOf(
            "intervalMinutes" to intervalMinutes,
            "screenOffResetSec" to screenOffResetSec
        )

        val workRequest = OneTimeWorkRequestBuilder<BootStartWorker>()
            .setInputData(data)
            .build()

        WorkManager.getInstance(context).enqueue(workRequest)
        Log.d("EyeBreak", "WorkManager task enqueued")
    }

    // Безопасное чтение — Flutter может хранить Int как Long
    private fun safeGetInt(
        prefs: android.content.SharedPreferences,
        key: String,
        default: Int
    ): Int {
        return try {
            prefs.getInt(key, default)
        } catch (e: ClassCastException) {
            try {
                prefs.getLong(key, default.toLong()).toInt()
            } catch (e2: Exception) {
                default
            }
        }
    }
}
