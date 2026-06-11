package com.example.eye_break

import android.app.*
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.IBinder
import android.os.SystemClock
import androidx.core.app.NotificationCompat
import java.util.Timer
import java.util.TimerTask

class EyeBreakForegroundService : Service() {

    companion object {
        const val ACTION_START = "ACTION_START"
        const val ACTION_STOP  = "ACTION_STOP"

        const val EXTRA_INTERVAL_MINUTES      = "intervalMinutes"
        const val EXTRA_NOTIFICATION_TITLE    = "notificationTitle"
        const val EXTRA_NOTIFICATION_BODIES   = "notificationBodies"
        const val EXTRA_SCREEN_OFF_RESET_SEC  = "screenOffResetSec"
        const val EXTRA_FREEZE_SEC            = "freezeSec"
        const val EXTRA_RESET_SEC             = "resetSec"

        const val NOTIFICATION_CHANNEL_SERVICE = "eye_break_service"
        const val NOTIFICATION_CHANNEL_ALERT   = "eye_break_alert"
        const val NOTIFICATION_ID_SERVICE = 1
        const val NOTIFICATION_ID_ALERT   = 2

        var isRunning = false
            private set
    }

    // ── Настройки ──────────────────────────────────────────────────────────
    private var intervalMs        = 20 * 60 * 1000L   // интервал напоминания
    private var screenOffResetMs  = 60_000L            // сброс при выключении экрана
    private var freezeThresholdMs = 0L                 // заморозка (0 = не используется на Android)
    private var resetThresholdMs  = 0L                 // сброс по паузе (0 = не используется)
    private var notificationTitle = "Eye Break"
    private var notificationBodies = listOf("Look away for 20 seconds.")

    // ── Состояние трёх таймеров ────────────────────────────────────────────
    private var t1Ms = 0L   // основной — накопленное активное время
    private var t2Ms = 0L   // сброс по паузе (резерв, на Android не используется активно)
    private var t3Ms = 0L   // заморозка (резерв)

    private var isScreenOn      = true
    private var screenOffTime   = 0L   // когда экран выключился
    private var tickTimer: Timer? = null
    private var screenReceiver: BroadcastReceiver? = null

    // ── Lifecycle ──────────────────────────────────────────────────────────

    override fun onCreate() {
        super.onCreate()
        createNotificationChannels()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START -> {
                applyExtras(intent)
                isRunning = true
                t1Ms = 0L; t2Ms = 0L; t3Ms = 0L
                startForeground(NOTIFICATION_ID_SERVICE, buildServiceNotification())
                registerScreenReceiver()
                startTicker()
            }
            ACTION_STOP -> {
                stopEverything()
                return START_NOT_STICKY
            }
        }
        return START_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        super.onTaskRemoved(rootIntent)
        if (!isRunning) return
        // Перезапускаем сервис через AlarmManager после смахивания приложения
        val restartIntent = Intent(applicationContext, EyeBreakForegroundService::class.java).apply {
            action = ACTION_START
            putExtra(EXTRA_INTERVAL_MINUTES, (intervalMs / 60_000).toInt())
            putExtra(EXTRA_NOTIFICATION_TITLE, notificationTitle)
            putStringArrayListExtra(EXTRA_NOTIFICATION_BODIES, ArrayList(notificationBodies))
            putExtra(EXTRA_SCREEN_OFF_RESET_SEC, (screenOffResetMs / 1000).toInt())
        }
        val pi = PendingIntent.getService(
            applicationContext, 1, restartIntent,
            PendingIntent.FLAG_ONE_SHOT or PendingIntent.FLAG_IMMUTABLE
        )
        val am = getSystemService(ALARM_SERVICE) as AlarmManager
        am.set(AlarmManager.ELAPSED_REALTIME, SystemClock.elapsedRealtime() + 1000, pi)
    }

    override fun onDestroy() {
        stopEverything()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    // ── Настройки из Intent ────────────────────────────────────────────────

    private fun applyExtras(intent: Intent) {
        val mins = intent.getIntExtra(EXTRA_INTERVAL_MINUTES, 20)
        intervalMs = mins * 60_000L
        notificationTitle = intent.getStringExtra(EXTRA_NOTIFICATION_TITLE) ?: "Eye Break"
        val bodies = intent.getStringArrayListExtra(EXTRA_NOTIFICATION_BODIES)
        if (!bodies.isNullOrEmpty()) notificationBodies = bodies
        screenOffResetMs  = intent.getIntExtra(EXTRA_SCREEN_OFF_RESET_SEC, 60) * 1000L
    }

    // ── Основной тикер (каждую секунду) ───────────────────────────────────

    private fun startTicker() {
        tickTimer?.cancel()
        tickTimer = Timer()
        tickTimer!!.scheduleAtFixedRate(object : TimerTask() {
            override fun run() {
                if (!isScreenOn) return   // экран выключен — таймер на паузе

                t1Ms += 1000
                if (t1Ms >= intervalMs) {
                    t1Ms = 0L
                    showBreakNotification()
                }
            }
        }, 1000, 1000)
    }

    private fun stopEverything() {
        tickTimer?.cancel()
        tickTimer = null
        unregisterScreenReceiver()
        isRunning = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    // ── BroadcastReceiver для событий экрана ──────────────────────────────

    private fun registerScreenReceiver() {
        screenReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                when (intent.action) {
                    Intent.ACTION_SCREEN_OFF -> {
                        isScreenOn = false
                        screenOffTime = SystemClock.elapsedRealtime()
                    }
                    Intent.ACTION_SCREEN_ON -> {
                        // ждём USER_PRESENT (разблокировку)
                    }
                    Intent.ACTION_USER_PRESENT -> {
                        val offDuration = SystemClock.elapsedRealtime() - screenOffTime
                        if (offDuration >= screenOffResetMs) {
                            // Экран был выключен дольше порога — сбрасываем таймер
                            t1Ms = 0L
                        }
                        // Иначе продолжаем с того же места
                        isScreenOn = true
                    }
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

    // ── Уведомления ───────────────────────────────────────────────────────

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(NotificationManager::class.java)
            NotificationChannel(
                NOTIFICATION_CHANNEL_SERVICE,
                "Eye Break — сервис",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                setShowBadge(false)
                manager.createNotificationChannel(this)
            }
            NotificationChannel(
                NOTIFICATION_CHANNEL_ALERT,
                "Eye Break — напоминания",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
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
            .setContentText("${intervalMs / 60_000} min")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(openIntent)
            .setOngoing(true)
            .setSilent(true)
            .build()
    }

    private fun showBreakNotification() {
        val body = notificationBodies.random()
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
