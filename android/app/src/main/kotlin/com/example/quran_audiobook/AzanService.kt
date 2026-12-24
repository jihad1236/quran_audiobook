package com.example.quran_audiobook

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager

/**
 * Foreground service that plays the whole azan with a Stop button.
 *
 * Audio comes from res/raw/azan.mp3 (and optionally res/raw/azan_fajr.mp3 for
 * Fajr). Without a file, the phone's alarm tone plays for 30 seconds.
 */
class AzanService : Service() {
    private var player: MediaPlayer? = null
    private var focus: AudioFocusRequest? = null
    private val handler = Handler(Looper.getMainLooper())
    private val timeout = Runnable { stopSelf() }

    private val attributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_ALARM)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent == null || intent.action == ACTION_STOP) {
            stopSelf()
            return START_NOT_STICKY
        }
        val prayer = intent.getStringExtra(AzanScheduler.EXTRA_PRAYER) ?: "prayer"
        val notification = buildNotification(prayer)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
        } else {
            startForeground(ID, notification)
        }
        play(prayer)
        return START_NOT_STICKY
    }

    private fun play(prayer: String) {
        release()
        val file = (if (prayer == "fajr") rawId("azan_fajr") else 0)
            .takeIf { it != 0 } ?: rawId("azan")
        val uri = if (file != 0) {
            Uri.parse("android.resource://$packageName/$file")
        } else {
            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
        }
        requestFocus()
        try {
            player = MediaPlayer().apply {
                setAudioAttributes(attributes)
                setWakeMode(applicationContext, PowerManager.PARTIAL_WAKE_LOCK)
                setDataSource(applicationContext, uri)
                setOnCompletionListener { stopSelf() }
                setOnErrorListener { _, _, _ -> stopSelf(); true }
                setOnPreparedListener { it.start() }
                prepareAsync()
            }
        } catch (e: Exception) {
            stopSelf()
            return
        }
        handler.postDelayed(timeout, if (file != 0) 10 * 60_000L else 30_000L)
    }

    private fun rawId(name: String) = resources.getIdentifier(name, "raw", packageName)

    /** Makes other media (including our own recitation) pause during the azan. */
    private fun requestFocus() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
            .setAudioAttributes(attributes)
            .build()
        audioManager().requestAudioFocus(request)
        focus = request
    }

    private fun release() {
        handler.removeCallbacks(timeout)
        player?.release()
        player = null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus?.let { audioManager().abandonAudioFocusRequest(it) }
        }
        focus = null
    }

    private fun audioManager() = getSystemService(Context.AUDIO_SERVICE) as AudioManager

    private fun buildNotification(prayer: String): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // The channel is silent: the service plays the audio itself.
            val channel = NotificationChannel(CHANNEL, "Azan", NotificationManager.IMPORTANCE_HIGH)
            channel.setSound(null, null)
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(Notification.PRIORITY_HIGH)
        }
        val stop = PendingIntent.getService(
            this, 0, Intent(this, AzanService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_IMMUTABLE,
        )
        val open = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE,
        )
        val name = prayer.replaceFirstChar { it.uppercase() }
        @Suppress("DEPRECATION")
        return builder
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle("$name time")
            .setContentText("It is time for $name prayer.")
            .setContentIntent(open)
            // Swiping the notification away also stops the azan (Android 14+).
            .setDeleteIntent(stop)
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .addAction(android.R.drawable.ic_media_pause, "Stop", stop)
            .build()
    }

    override fun onDestroy() {
        release()
        super.onDestroy()
    }

    private companion object {
        const val ACTION_STOP = "com.example.quran_audiobook.AZAN_STOP"
        const val CHANNEL = "azan"
        const val ID = 4201
    }
}
