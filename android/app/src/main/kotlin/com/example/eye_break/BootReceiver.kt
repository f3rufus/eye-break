package com.example.eye_break

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

/**
 * Запускает сервис автоматически после перезагрузки устройства.
 * Настройки (интервал) берутся из SharedPreferences.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return

        val prefs = context.getSharedPreferences("eye_break_prefs", Context.MODE_PRIVATE)
        val enabled = prefs.getBoolean("enabled", false)
        val intervalMinutes = prefs.getInt("interval_minutes", 20)

        if (!enabled) return

        val serviceIntent = Intent(context, EyeBreakForegroundService::class.java).apply {
            action = EyeBreakForegroundService.ACTION_START
            putExtra(EyeBreakForegroundService.EXTRA_INTERVAL_MINUTES, intervalMinutes)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(serviceIntent)
        } else {
            context.startService(serviceIntent)
        }
    }
}
