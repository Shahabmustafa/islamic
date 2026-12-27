package com.noorvia.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.SystemClock
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews

/**
 * Home-screen widget: the next prayer with a live countdown and today's five prayer times.
 *
 * The Flutter app writes the upcoming week of prayer times (already translated and formatted
 * for the chosen location and language) through the `home_widget` plugin. The widget only
 * picks the next one from that list, so it keeps working while the app is closed. An alarm at
 * each prayer time, and whenever the streak changes, refreshes it. Opening the app tops the
 * data up again.
 */
class PrayerWidgetProvider : AppWidgetProvider() {

    private class Entry(val day: Int, val name: String, val time: String, val at: Long)

    /** The streak line that holds from [at] until the next one. */
    private class Streak(val at: Long, val text: String)

    private class Data(
        val entries: List<Entry>,
        val streaks: List<Streak>,
        val place: String,
        val countdownFormat: String,
        val labelOpen: String,
        val rtl: Boolean,
    ) {
        /** Empty when there is no streak to show. */
        fun streakAt(now: Long) = streaks.lastOrNull { it.at <= now }?.text.orEmpty()
    }

    /** What fits in the widget at its current size. [scale] multiplies every text size. */
    private class Fit(val scale: Float, val showDetail: Boolean, val showStreak: Boolean, val showRow: Boolean)

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val data = load(context)
        for (id in ids) manager.updateAppWidget(id, build(context, data, manager.getAppWidgetOptions(id)))
        schedule(context, data)
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        manager.updateAppWidget(id, build(context, load(context), options))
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
        val streaks = (p.getString("streak", "") ?: "").lines().mapNotNull { line ->
            val at = line.substringBefore('|').toLongOrNull() ?: return@mapNotNull null
            Streak(at, line.substringAfter('|', ""))
        }
        return Data(
            entries,
            streaks,
            p.getString("place", "") ?: "",
            p.getString("countdown_format", "in %s") ?: "in %s",
            p.getString("label_open", null) ?: "Open the app to load prayer times",
            p.getString("rtl", "0") == "1",
        )
    }

    /**
     * Follows the phone's font size as far as the widget has room for it. When it is too small
     * for everything, the streak goes first, then the place and countdown line, then the row of
     * times. The streak only gets room that is left at normal text size.
     */
    private fun fit(context: Context, options: Bundle, hasStreak: Boolean): Fit {
        // Portrait size. Some launchers report nothing until the first resize.
        val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH).takeIf { it > 0 } ?: 250
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT).takeIf { it > 0 } ?: 110
        val font = context.resources.configuration.fontScale
        val rowFit = (width - PADDING_X - ROW_GAPS) / ROW_WIDTH
        val headFit = (width - PADDING_X) / HEADLINE_WIDTH
        val showRow = rowFit >= ROW_MIN_SCALE
        val widthFit = if (showRow) minOf(rowFit, headFit) else headFit
        val rowHeight = if (showRow) ROW_HEIGHT else 0f
        val fullFit = (height - PADDING_Y) / (HEADLINE_HEIGHT + DETAIL_HEIGHT + rowHeight)
        val showDetail = fullFit >= ROW_MIN_SCALE
        val streakFit = (height - PADDING_Y) / (HEADLINE_HEIGHT + DETAIL_HEIGHT + rowHeight + STREAK_HEIGHT)
        val showStreak = hasStreak && streakFit >= 1f
        val heightFit = when {
            showStreak -> streakFit
            showDetail -> fullFit
            else -> (height - PADDING_Y) / (HEADLINE_HEIGHT + rowHeight)
        }
        return Fit(minOf(font, widthFit, heightFit).coerceAtLeast(MIN_SCALE), showDetail, showStreak, showRow)
    }

    private fun build(context: Context, d: Data, options: Bundle): RemoteViews {
        val v = RemoteViews(context.packageName, R.layout.prayer_widget)
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
        if (launch != null) {
            v.setOnClickPendingIntent(
                R.id.widget_root,
                PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE),
            )
        }
        // The app language decides the direction, not the phone language.
        v.setInt(R.id.widget_root, "setLayoutDirection", if (d.rtl) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR)

        val now = System.currentTimeMillis()
        val next = d.entries.firstOrNull { it.at > now }
        val streak = d.streakAt(now)
        val fit = fit(context, options, streak.isNotEmpty())

        v.setViewVisibility(R.id.message, if (next == null) View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.headline, if (next == null) View.GONE else View.VISIBLE)
        v.setViewVisibility(R.id.detail, if (next != null && fit.showDetail) View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.streak, if (next != null && fit.showStreak) View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.row, if (next != null && fit.showRow) View.VISIBLE else View.GONE)
        if (next == null) {
            v.setTextViewText(R.id.message, d.labelOpen)
            return v
        }

        v.setText(R.id.next_name, next.name, 28f * fit.scale)
        v.setText(R.id.next_time, next.time, 20f * fit.scale)
        v.setText(R.id.streak, streak, 14f * fit.scale)
        v.setText(R.id.place, d.place, 13f * fit.scale)
        v.setTextViewTextSize(R.id.countdown, TypedValue.COMPLEX_UNIT_DIP, 13f * fit.scale)
        v.setChronometerCountDown(R.id.countdown, true)
        v.setChronometer(R.id.countdown, SystemClock.elapsedRealtime() + (next.at - now), d.countdownFormat, true)

        v.removeAllViews(R.id.row)
        d.entries.filter { it.day == next.day }.forEachIndexed { i, e ->
            if (i > 0) v.addView(R.id.row, RemoteViews(context.packageName, R.layout.prayer_widget_gap))
            val layout = when {
                e.at == next.at -> R.layout.prayer_widget_cell_next
                e.at <= now -> R.layout.prayer_widget_cell_past
                else -> R.layout.prayer_widget_cell
            }
            val cell = RemoteViews(context.packageName, layout)
            cell.setText(R.id.cell_name, e.name, 12f * fit.scale)
            // The order of the day makes AM and PM clear here; the headline shows them in full.
            cell.setText(R.id.cell_time, e.time.substringBefore(' '), 14f * fit.scale)
            v.addView(R.id.row, cell)
        }
        return v
    }

    private fun RemoteViews.setText(id: Int, text: String, sizeDp: Float) {
        setTextViewText(id, text)
        setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_DIP, sizeDp)
    }

    private fun schedule(context: Context, d: Data) {
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val now = System.currentTimeMillis()
        val times = d.entries.map { it.at } + d.streaks.map { it.at }
        val next = times.filter { it > now }.minOrNull() ?: return
        // Inexact on purpose: needs no special permission, and a few seconds' delay is fine.
        alarms.set(AlarmManager.RTC, next + 1000, tickIntent(context))
    }

    private fun tickIntent(context: Context): PendingIntent {
        val intent = Intent(context, PrayerWidgetProvider::class.java).setAction(ACTION_TICK)
        return PendingIntent.getBroadcast(context, 1, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    companion object {
        private const val PREFS = "HomeWidgetPreferences"
        private const val ACTION_TICK = "com.noorvia.app.PRAYER_WIDGET_TICK"

        // Space the content of prayer_widget.xml needs at normal font size, in dp.
        private const val PADDING_X = 32f
        private const val PADDING_Y = 24f
        private const val HEADLINE_WIDTH = 190f
        private const val HEADLINE_HEIGHT = 50f
        private const val DETAIL_HEIGHT = 25f
        private const val STREAK_HEIGHT = 12f // plus the gap that DETAIL_HEIGHT already has
        private const val ROW_WIDTH = 190f
        private const val ROW_GAPS = 24f
        private const val ROW_HEIGHT = 36f
        private const val ROW_MIN_SCALE = 0.85f
        private const val MIN_SCALE = 0.75f
    }
}
