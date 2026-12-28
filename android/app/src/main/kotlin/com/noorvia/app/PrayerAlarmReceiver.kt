package com.noorvia.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock

/** Shows a prayer alert when its alarm fires, and queues alarms again after a reboot or update. */
class PrayerAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != PrayerAlarms.ACTION_ALERT) {
            // Reboot, app update, or the exact-alarm permission was granted.
            PrayerAlarms.queueNext(context)
            return
        }
        val alert = PrayerAlert(
            intent.getLongExtra(PrayerAlarms.EXTRA_AT, 0),
            intent.getStringExtra(PrayerAlarms.EXTRA_TITLE) ?: return,
            intent.getStringExtra(PrayerAlarms.EXTRA_BODY) ?: "",
            intent.getStringExtra(PrayerAlarms.EXTRA_VOICE),
        )
        val isTest = intent.getBooleanExtra(PrayerAlarms.EXTRA_TEST, false)
        if (!isTest) PrayerAlarms.queueNext(context)
        if (!isTest && !PrayerAlarms.claim(context, alert.at)) return
        if (PrayerAlarms.show(context, alert)) watchButtons(context.applicationContext, alert)
    }

    /**
     * While the voice plays, a press of the power or volume button silences it. The system plays
     * the sound, so nothing here can stop the alert itself from being heard.
     *
     * This looks at the screen and the volume instead of waiting for their broadcasts: Android 14
     * hands an app one broadcast at a time, so those would only arrive after this one is finished.
     */
    private fun watchButtons(context: Context, alert: PrayerAlert) {
        val power = context.getSystemService(PowerManager::class.java) ?: return
        val audio = context.getSystemService(AudioManager::class.java) ?: return
        fun volume() = STREAMS.map { audio.getStreamVolume(it) }

        val pending = goAsync()
        val handler = Handler(Looper.getMainLooper())
        val started = SystemClock.elapsedRealtime()
        val volumeBefore = volume()
        var screenOn = power.isInteractive
        handler.post(
            object : Runnable {
                override fun run() {
                    val played = SystemClock.elapsedRealtime() - started
                    val on = power.isInteractive
                    // Some phones light the screen for every notification; that is no button press.
                    if (on && played < SCREEN_WAKE_MS) screenOn = true
                    if (on != screenOn || volume() != volumeBefore) {
                        PrayerAlarms.silence(context, alert)
                    } else if (played < SOUND_MS) {
                        handler.postDelayed(this, CHECK_MS)
                        return
                    }
                    pending.finish()
                }
            },
        )
    }

    private companion object {
        /**
         * A little longer than the longest recording, allahu_akbar_lebanon.ogg, which is 6.9
         * seconds. Must stay well below the 10 seconds Android gives a foreground broadcast.
         */
        const val SOUND_MS = 7500L
        const val SCREEN_WAKE_MS = 1500L
        const val CHECK_MS = 100L

        /** The volume button changes one of these, depending on the phone and what is playing. */
        val STREAMS = listOf(AudioManager.STREAM_NOTIFICATION, AudioManager.STREAM_RING, AudioManager.STREAM_MUSIC)
    }
}
