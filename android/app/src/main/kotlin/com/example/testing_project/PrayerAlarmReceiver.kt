package com.example.testing_project

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Handler
import android.os.Looper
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
        )
        val isTest = intent.getBooleanExtra(PrayerAlarms.EXTRA_TEST, false)
        if (!isTest) PrayerAlarms.queueNext(context)
        if (!isTest && !PrayerAlarms.claim(context, alert.at)) return
        if (PrayerAlarms.show(context, alert)) listenForButtons(context.applicationContext, alert)
    }

    /**
     * While the voice plays, a press of the power or volume button silences it. The system plays
     * the sound, so nothing here can stop the alert itself from being heard.
     */
    private fun listenForButtons(context: Context, alert: PrayerAlert) {
        val pending = goAsync()
        val handler = Handler(Looper.getMainLooper())
        val started = SystemClock.elapsedRealtime()
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction("android.media.VOLUME_CHANGED_ACTION")
        }
        var done = false
        lateinit var buttons: BroadcastReceiver
        fun finish() {
            if (done) return
            done = true
            handler.removeCallbacksAndMessages(null)
            context.unregisterReceiver(buttons)
            pending.finish()
        }
        buttons = object : BroadcastReceiver() {
            override fun onReceive(c: Context, i: Intent) {
                // Some phones light the screen for every notification; that is not a button press.
                val wokenByAlert = i.action == Intent.ACTION_SCREEN_ON &&
                    SystemClock.elapsedRealtime() - started < SCREEN_WAKE_MS
                if (done || wokenByAlert) return
                PrayerAlarms.silence(context, alert)
                finish()
            }
        }
        if (Build.VERSION.SDK_INT >= 33) {
            context.registerReceiver(buttons, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            context.registerReceiver(buttons, filter)
        }
        handler.postDelayed({ finish() }, SOUND_MS)
    }

    private companion object {
        /** A little longer than allahu_akbar.ogg, which is 4.3 seconds. */
        const val SOUND_MS = 6000L
        const val SCREEN_WAKE_MS = 1500L
    }
}
