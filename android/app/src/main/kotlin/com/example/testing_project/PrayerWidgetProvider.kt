package com.example.testing_project

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews

/**
 * Home-screen widget: the next prayer with a live countdown and today's five prayer times.
 *
 * The Flutter app writes the upcoming week of prayer times (already translated and formatted
 * for the chosen location and language) through the `home_widget` plugin. The widget only
 * picks the next one from that list, so it keeps working while the app is closed. An alarm at
 * each prayer time refreshes it, and opening the app tops the data up again.
 */
class PrayerWidgetProvider : AppWidgetProvider() {

    private class Entry(val day: Int, val name: String, val time: String, val at: Long)

    private class Data(val entries: List<Entry>, val place: String, val labelNext: String, val labelOpen: String)

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val data = load(context)
        for (id in ids) manager.updateAppWidget(id, build(context, data))
        schedule(context, data)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_TICK) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, PrayerWidgetProvider::class.java))
            if (ids.isNotEmpty()) onUpdate(context, manager, ids)
        }
    }

    override fun onDisabled(context: Context) {
        context.getSystemService(AlarmManager::class.java)?.cancel(tickIntent(context))
    }

    private fun load(context: Context): Data {
        val p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val entries = (p.getString("entries", "") ?: "").lines().mapNotNull { line ->
            val f = line.split("|")
            if (f.size < 4) return@mapNotNull null
            val day = f[0].toIntOrNull() ?: return@mapNotNull null
            val at = f[3].toLongOrNull() ?: return@mapNotNull null
            // name and time are shown as written by the app; "|" never occurs in them.
            Entry(day, f[1], f[2], at)
        }
        return Data(
            entries,
            p.getString("place", "") ?: "",
            p.getString("label_next", "NEXT PRAYER") ?: "NEXT PRAYER",
            p.getString("label_open", "Open Noor to load prayer times") ?: "",
        )
    }

    private fun build(context: Context, d: Data): RemoteViews {
        val v = RemoteViews(context.packageName, R.layout.prayer_widget)
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
        if (launch != null) {
            v.setOnClickPendingIntent(
                R.id.widget_root,
                PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE),
            )
        }
        v.setTextViewText(R.id.lbl_next, d.labelNext)
        v.setTextViewText(R.id.place, d.place)

        val now = System.currentTimeMillis()
        val next = d.entries.firstOrNull { it.at > now }
        val names = intArrayOf(R.id.name0, R.id.name1, R.id.name2, R.id.name3, R.id.name4)
        val times = intArrayOf(R.id.time0, R.id.time1, R.id.time2, R.id.time3, R.id.time4)
        val cols = intArrayOf(R.id.col0, R.id.col1, R.id.col2, R.id.col3, R.id.col4)

        if (next == null) {
            v.setTextViewText(R.id.next_name, d.labelOpen)
            v.setTextViewTextSize(R.id.next_name, android.util.TypedValue.COMPLEX_UNIT_SP, 14f)
            v.setTextViewText(R.id.next_time, "")
            v.setViewVisibility(R.id.countdown, View.GONE)
            v.setViewVisibility(R.id.row, View.GONE)
            return v
        }

        v.setTextViewTextSize(R.id.next_name, android.util.TypedValue.COMPLEX_UNIT_SP, 26f)
        v.setTextViewText(R.id.next_name, next.name)
        v.setTextViewText(R.id.next_time, next.time)
        v.setViewVisibility(R.id.countdown, View.VISIBLE)
        v.setViewVisibility(R.id.row, View.VISIBLE)
        v.setChronometerCountDown(R.id.countdown, true)
        v.setChronometer(R.id.countdown, SystemClock.elapsedRealtime() + (next.at - now), null, true)

        val day = d.entries.filter { it.day == next.day }
        for (i in 0 until 5) {
            val e = day.getOrNull(i)
            v.setTextViewText(names[i], e?.name ?: "")
            v.setTextViewText(times[i], e?.time ?: "")
            v.setInt(cols[i], "setBackgroundResource", if (e != null && e.at == next.at) R.drawable.widget_chip_active else 0)
        }
        return v
    }

    private fun schedule(context: Context, d: Data) {
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val now = System.currentTimeMillis()
        val next = d.entries.firstOrNull { it.at > now } ?: return
        // Inexact on purpose: needs no special permission, and a few seconds' delay is fine.
        alarms.set(AlarmManager.RTC, next.at + 1000, tickIntent(context))
    }

    private fun tickIntent(context: Context): PendingIntent {
        val intent = Intent(context, PrayerWidgetProvider::class.java).setAction(ACTION_TICK)
        return PendingIntent.getBroadcast(context, 1, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    companion object {
        private const val PREFS = "HomeWidgetPreferences"
        private const val ACTION_TICK = "com.example.testing_project.PRAYER_WIDGET_TICK"
    }
}
