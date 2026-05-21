package com.example.eye_break

import android.app.*
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.CountDownTimer
import android.os.IBinder
import android.os.SystemClock
import androidx.core.app.NotificationCompat

class EyeBreakForegroundService : Service() {

    companion object {
        const val ACTION_START = "ACTION_START"
        const val ACTION_STOP = "ACTION_STOP"
        const val EXTRA_INTERVAL_MINUTES = "intervalMinutes"
        const val EXTRA_NOTIFICATION_TITLE = "notificationTitle"
        const val EXTRA_NOTIFICATION_BODIES = "notificationBodies"

        const val NOTIFICATION_CHANNEL_SERVICE = "eye_break_service"
        const val NOTIFICATION_CHANNEL_ALERT = "eye_break_alert"
        const val NOTIFICATION_ID_SERVICE = 1
        const val NOTIFICATION_ID_ALERT = 2

        const val SCREEN_OFF_RESET_THRESHOLD_MS = 60_000L

        var isRunning = false
            private set
    }

    private var intervalMinutes: Int = 20
    private var notificationTitle: String = "Eye Break"
    private var notificationBodies: List<String> = listOf("Look 20 feet away for 20 seconds.")

    private var timer: CountDownTimer? = null
    private var screenReceiver: BroadcastReceiver? = null
    private var isScreenOn = true
    private var elapsedBeforeScreenOff: Long = 0L
    private var screenOffTimestamp: Long = 0L

    // -------------------------------------------------------------------------
    // Lifecycle
    // -------------------------------------------------------------------------

    override fun onCreate() {
        super.onCreate()
        createNotificationChannels()
        registerScreenReceiver()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START -> {
                intervalMinutes = intent.getIntExtra(EXTRA_INTERVAL_MINUTES, 20)
                notificationTitle = intent.getStringExtra(EXTRA_NOTIFICATION_TITLE) ?: "Eye Break"
                notificationBodies = intent.getStringArrayListExtra(EXTRA_NOTIFICATION_BODIES)
                    ?: listOf("Look 20 feet away for 20 seconds.")

                isRunning = true
                elapsedBeforeScreenOff = 0L
                startForeground(NOTIFICATION_ID_SERVICE, buildServiceNotification())
                startTimer(remainingMs())
            }
            ACTION_STOP -> {
                stopTimer()
                isRunning = false
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    stopForeground(STOP_FOREGROUND_REMOVE)
                } else {
                    @Suppress("DEPRECATION")
                    stopForeground(true)
                }
                stopSelf()
            }
        }
        return START_STICKY
    }

    override fun onDestroy() {
        stopTimer()
        unregisterScreenReceiver()
        isRunning = false
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    // -------------------------------------------------------------------------
    // Timer
    // -------------------------------------------------------------------------

    private fun remainingMs(): Long {
        val totalMs = intervalMinutes * 60 * 1000L
        return (totalMs - elapsedBeforeScreenOff).coerceAtLeast(1000L)
    }

    private fun startTimer(durationMs: Long) {
        stopTimer()
        timer = object : CountDownTimer(durationMs, 1000L) {
            override fun onTick(millisUntilFinished: Long) {
                elapsedBeforeScreenOff = intervalMinutes * 60 * 1000L - millisUntilFinished
            }
            override fun onFinish() {
                elapsedBeforeScreenOff = 0L
                if (isScreenOn) showBreakNotification()
                startTimer(intervalMinutes * 60 * 1000L)
            }
        }.start()
    }

    private fun stopTimer() {
        timer?.cancel()
        timer = null
    }

    // -------------------------------------------------------------------------
    // Screen events
    // -------------------------------------------------------------------------

    private fun onScreenOff() {
        isScreenOn = false
        screenOffTimestamp = SystemClock.elapsedRealtime()
        stopTimer()
    }

    private fun onScreenUnlocked() {
        isScreenOn = true
        val offDuration = SystemClock.elapsedRealtime() - screenOffTimestamp
        if (offDuration >= SCREEN_OFF_RESET_THRESHOLD_MS) {
            elapsedBeforeScreenOff = 0L
        }
        startTimer(remainingMs())
    }

    private fun onScreenOn() {
        isScreenOn = true
        // Таймер запустим только по USER_PRESENT
    }

    // -------------------------------------------------------------------------
    // BroadcastReceiver
    // -------------------------------------------------------------------------

    private fun registerScreenReceiver() {
        screenReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                when (intent.action) {
                    Intent.ACTION_SCREEN_OFF -> onScreenOff()
                    Intent.ACTION_SCREEN_ON -> onScreenOn()
                    Intent.ACTION_USER_PRESENT -> onScreenUnlocked()
                }
            }
        }
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        registerReceiver(screenReceiver, filter)
    }

    private fun unregisterScreenReceiver() {
        screenReceiver?.let {
            try { unregisterReceiver(it) } catch (_: Exception) {}
        }
        screenReceiver = null
    }

    // -------------------------------------------------------------------------
    // Notifications
    // -------------------------------------------------------------------------

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(NotificationManager::class.java)

            NotificationChannel(
                NOTIFICATION_CHANNEL_SERVICE,
                "Eye Break — service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Background timer"
                setShowBadge(false)
                manager.createNotificationChannel(this)
            }

            NotificationChannel(
                NOTIFICATION_CHANNEL_ALERT,
                "Eye Break — reminders",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Eye break reminders"
                manager.createNotificationChannel(this)
            }
        }
    }

    private fun buildServiceNotification(): Notification {
        val openIntent = PendingIntent.getActivity(
            this, 0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE
        )
        return NotificationCompat.Builder(this, NOTIFICATION_CHANNEL_SERVICE)
            .setContentTitle(notificationTitle)
            .setContentText("$intervalMinutes min")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(openIntent)
            .setOngoing(true)
            .setSilent(true)
            .build()
    }

    private fun showBreakNotification() {
        // Случайный вариант текста
        val body = notificationBodies.randomOrNull()
            ?: "Look into the distance for 20 seconds."

        val openIntent = PendingIntent.getActivity(
            this, 0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE
        )
        val notification = NotificationCompat.Builder(this, NOTIFICATION_CHANNEL_ALERT)
            .setContentTitle(notificationTitle)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(openIntent)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .build()

        val manager = getSystemService(NotificationManager::class.java)
        manager.notify(NOTIFICATION_ID_ALERT, notification)
    }
}
