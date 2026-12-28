package com.noorvia.app

import android.app.ActivityManager
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.media.AudioAttributes
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/** One prayer alert, with its texts already translated by the app. */
class PrayerAlert(
    val at: Long,
    val title: String,
    val body: String,
    /** A recording in res/raw, [PrayerAlarms.MUTE], or null for the one chosen for all prayers. */
    val voice: String? = null,
)

/**
 * Prayer alerts that keep working when the app is never opened.
 *
 * The app hands over a year of prayer times. Only the next few are given to the system at a
 * time, because Android caps the alarms of one app; every alert that fires, every reboot and
 * every app update then queues the following ones from the saved list.
 */
object PrayerAlarms {
    const val ACTION_ALERT = "com.noorvia.app.PRAYER_ALERT"
    const val EXTRA_AT = "at"
    const val EXTRA_TITLE = "title"
    const val EXTRA_BODY = "body"
    const val EXTRA_VOICE = "voice"
    const val EXTRA_TEST = "test"

    /** Shows the alert without sound. */
    const val MUTE = "mute"

    /** The recording used until the user chooses another one. See lib/data/takbir_voices.dart. */
    private const val DEFAULT_VOICE = "allahu_akbar"

    /**
     * Android fixes the sound of a channel when it is created, so every voice has its own:
     * this id for the default one, and this id plus "_lebanon" for allahu_akbar_lebanon.
     */
    private const val CHANNEL = "prayer_times_takbir"
    private const val QUIET_CHANNEL = "prayer_times_quiet"
    private const val NOTIFICATION_ID = 100
    private const val TAG = "PrayerAlarms"

    /** More than one, so that a single alarm the phone drops does not end the chain. */
    private const val QUEUED = 10
    private const val TEST_REQUEST = 1000

    /** An alert this late is shown without sound: the adhan must not be heard at a wrong time. */
    private const val LATE_MS = 15 * 60 * 1000L

    // Device-protected, so alerts also work after a reboot before the first unlock.
    private fun prefs(context: Context): SharedPreferences {
        val c = if (Build.VERSION.SDK_INT >= 24) context.createDeviceProtectedStorageContext() else context
        return c.getSharedPreferences("prayer_alarms", Context.MODE_PRIVATE)
    }

    /**
     * One alert per line: `epochMillis,voice|title|body`. Lines saved by older versions of the
     * app have no voice. An empty list turns the alerts off.
     */
    fun save(context: Context, lines: String) {
        prefs(context).edit().putString("alerts", lines).commit()
        createChannels(context)
        queueNext(context)
    }

    /** Chooses the recording for the test and for alerts that name none, by its name in res/raw. */
    fun setVoice(context: Context, voice: String) {
        prefs(context).edit().putString("voice", voice).commit()
        createChannels(context)
    }

    private fun voice(context: Context, wanted: String? = null): String {
        val saved = wanted ?: prefs(context).getString("voice", null) ?: return DEFAULT_VOICE
        // A recording that a later version of the app no longer has would leave alerts silent.
        val exists = context.resources.getIdentifier(saved, "raw", context.packageName) != 0
        return if (exists) saved else DEFAULT_VOICE
    }

    private fun channel(voice: String) = CHANNEL + voice.removePrefix(DEFAULT_VOICE)

    /** The recordings that the saved alerts play. */
    private fun voicesInUse(context: Context): Set<String> =
        saved(context).map { it.voice }.distinct().filter { it != MUTE }.map { voice(context, it) }.toSet()

    private fun saved(context: Context): Sequence<PrayerAlert> =
        (prefs(context).getString("alerts", "") ?: "").lineSequence().mapNotNull { line ->
            val f = line.split("|", limit = 3)
            val at = f[0].substringBefore(',').toLongOrNull()
            val voice = f[0].substringAfter(',', "").ifEmpty { null }
            if (f.size < 3 || at == null) null else PrayerAlert(at, f[1], f[2], voice)
        }

    private fun upcoming(context: Context): List<PrayerAlert> {
        val now = System.currentTimeMillis()
        return saved(context).filter { it.at > now }.take(QUEUED).toList()
    }

    fun queueNext(context: Context) {
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val next = upcoming(context)
        for (i in 0 until QUEUED) {
            val alert = next.getOrNull(i)
            if (alert == null) {
                alarms.cancel(intent(context, i, PrayerAlert(0, "", ""), false))
            } else {
                set(context, alarms, alert.at, intent(context, i, alert, false))
            }
        }
    }

    /** Sends a test through the same alarm, receiver and channel as a real alert. */
    fun test(context: Context, delayMs: Long, title: String, body: String) {
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val at = System.currentTimeMillis() + delayMs
        set(context, alarms, at, intent(context, TEST_REQUEST, PrayerAlert(at, title, body), true))
    }

    private fun set(context: Context, alarms: AlarmManager, at: Long, intent: PendingIntent) {
        try {
            if (canBeExact(context)) {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
                return
            }
        } catch (_: SecurityException) {
            // The permission was taken away between the check and the call.
        }
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
    }

    private fun intent(context: Context, request: Int, alert: PrayerAlert, test: Boolean): PendingIntent {
        val i = Intent(context, PrayerAlarmReceiver::class.java)
            .setAction(ACTION_ALERT)
            // Goes ahead of background work, such as everything a phone starts after a reboot.
            .addFlags(Intent.FLAG_RECEIVER_FOREGROUND)
            .putExtra(EXTRA_AT, alert.at)
            .putExtra(EXTRA_TITLE, alert.title)
            .putExtra(EXTRA_BODY, alert.body)
            .putExtra(EXTRA_VOICE, alert.voice)
            .putExtra(EXTRA_TEST, test)
        return PendingIntent.getBroadcast(
            context, request, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    /**
     * True when the alert should be shown now. False when it was shown already, so no prayer is
     * announced twice, and when a later prayer has begun: a phone that held alarms back delivers
     * them together in any order, and an old one must not replace the current one.
     */
    fun claim(context: Context, at: Long): Boolean {
        val now = System.currentTimeMillis()
        if (saved(context).any { it.at > at && it.at <= now }) {
            Log.i(TAG, "Alert not shown: a later prayer has begun")
            return false
        }
        val p = prefs(context)
        if (p.getLong("lastShown", 0) == at) {
            Log.i(TAG, "Alert not shown: it was shown before")
            return false
        }
        p.edit().putLong("lastShown", at).commit()
        return true
    }

    /** Shows the alert. Returns true when it was posted with the sound. */
    fun show(context: Context, alert: PrayerAlert): Boolean {
        val quiet = alert.voice == MUTE || System.currentTimeMillis() - alert.at > LATE_MS
        post(context, alert, quiet)
        return !quiet
    }

    /** Stops the voice and leaves the alert on screen. */
    fun silence(context: Context, alert: PrayerAlert) {
        NotificationManagerCompat.from(context).cancel(NOTIFICATION_ID)
        post(context, alert, quiet = true)
    }

    private fun post(context: Context, alert: PrayerAlert, quiet: Boolean) {
        val manager = NotificationManagerCompat.from(context)
        if (!manager.areNotificationsEnabled()) {
            Log.w(TAG, "Alert not shown: notifications are blocked")
            return
        }
        val voice = if (quiet) null else voice(context, alert.voice)
        createChannels(context, voice)
        val b = NotificationCompat.Builder(context, if (voice == null) QUIET_CHANNEL else channel(voice))
            .setSmallIcon(R.drawable.ic_stat_noor)
            .setContentTitle(alert.title)
            .setContentText(alert.body)
            .setWhen(alert.at)
            .setShowWhen(true)
            .setAutoCancel(true)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
        // Only used before Android 8, which has no channels.
        if (voice == null) {
            b.setPriority(NotificationCompat.PRIORITY_LOW)
        } else {
            b.setPriority(NotificationCompat.PRIORITY_HIGH)
                .setSound(soundUri(context, voice), AudioManager.STREAM_NOTIFICATION)
                .setDefaults(Notification.DEFAULT_VIBRATE)
        }
        context.packageManager.getLaunchIntentForPackage(context.packageName)?.let {
            b.setContentIntent(
                PendingIntent.getActivity(
                    context, 0, it, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )
        }
        try {
            manager.notify(NOTIFICATION_ID, b.build())
        } catch (_: SecurityException) {
            // Notifications were blocked a moment ago; the app shows that in its checks.
        }
    }

    fun soundUri(context: Context, voice: String): Uri =
        Uri.parse("${ContentResolver.SCHEME_ANDROID_RESOURCE}://${context.packageName}/raw/$voice")

    /** One channel for each voice in use, for the one of the test, and for [extra]. */
    private fun createChannels(context: Context, extra: String? = null) {
        if (Build.VERSION.SDK_INT < 26) return
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        val voices = voicesInUse(context) + voice(context) + setOfNotNull(extra)
        // Only the chosen voices are listed in the system settings.
        val ids = voices.map { channel(it) }
        for (old in manager.notificationChannels) {
            if (old.id.startsWith(CHANNEL) && old.id !in ids) manager.deleteNotificationChannel(old.id)
        }
        for (voice in voices) {
            // The file name tells several voices apart, such as "Prayer times (lebanon)".
            val label = voice.removePrefix(DEFAULT_VOICE).removePrefix("_").ifEmpty { "morocco" }
            val name = if (voices.size == 1) "Prayer times" else "Prayer times ($label)"
            manager.createNotificationChannel(
                NotificationChannel(channel(voice), name, NotificationManager.IMPORTANCE_HIGH).apply {
                    description = "Says \"Allahu Akbar\" at the start of a prayer"
                    enableVibration(true)
                    setSound(
                        soundUri(context, voice),
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build(),
                    )
                },
            )
        }
        manager.createNotificationChannel(
            NotificationChannel(QUIET_CHANNEL, "Prayer times, silenced", NotificationManager.IMPORTANCE_LOW).apply {
                description = "Prayers you muted, and alerts you silenced or that the phone delivered late"
            },
        )
    }

    private fun canBeExact(context: Context): Boolean =
        Build.VERSION.SDK_INT < 31 ||
            context.getSystemService(AlarmManager::class.java)?.canScheduleExactAlarms() == true

    /** Everything on this phone that can stop or delay an alert. */
    fun status(context: Context): Map<String, Any?> {
        createChannels(context)
        val power = context.getSystemService(PowerManager::class.java)
        val activity = context.getSystemService(ActivityManager::class.java)
        val audio = context.getSystemService(AudioManager::class.java)
        var channelOk = true
        if (Build.VERSION.SDK_INT >= 26) {
            val manager = context.getSystemService(NotificationManager::class.java)
            channelOk = voicesInUse(context).all {
                val c = manager?.getNotificationChannel(channel(it))
                c != null && c.importance >= NotificationManager.IMPORTANCE_DEFAULT && c.sound != null
            }
        }
        val restricted = Build.VERSION.SDK_INT >= 28 && activity?.isBackgroundRestricted == true
        return mapOf(
            "notifications" to NotificationManagerCompat.from(context).areNotificationsEnabled(),
            "channel" to channelOk,
            "exact" to canBeExact(context),
            "battery" to (!restricted && power?.isIgnoringBatteryOptimizations(context.packageName) == true),
            "volume" to ((audio?.getStreamVolume(AudioManager.STREAM_NOTIFICATION) ?: 1) > 0),
            "manufacturer" to Build.MANUFACTURER,
            "nextAt" to upcoming(context).firstOrNull()?.at,
        )
    }
}
