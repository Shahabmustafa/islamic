package com.noorvia.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.Typeface
import android.os.Bundle
import android.os.SystemClock
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import kotlin.math.ceil
import kotlin.math.roundToInt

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
    private class Fit(
        val scale: Float,
        val nameWidth: Float,
        val showDetail: Boolean,
        val showStreak: Boolean,
        val showRow: Boolean,
    )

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
     * Follows the phone's font size as far as the widget has room for it, and grows the text a
     * little in a large widget. When it is too small for everything, the streak goes first, then
     * the place and countdown line. The row of times goes when the widget is too narrow for it.
     * All sizes are in dp.
     */
    private fun fit(context: Context, options: Bundle, next: Entry, day: List<Entry>, hasStreak: Boolean): Fit {
        // Portrait size. Some launchers report nothing until the first resize.
        val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH).takeIf { it > 0 } ?: 250
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT).takeIf { it > 0 } ?: 110
        val inner = width - PADDING_X

        // Measured, because the names differ in length between languages.
        val rowWidth = day.map {
            maxOf(textWidth(it.name, CELL_NAME, Typeface.DEFAULT_BOLD), textWidth(clock(it), CELL_TIME, Typeface.DEFAULT_BOLD))
        }.sum()
        val rowFit = (inner - ROW_GAPS) / rowWidth
        val showRow = rowFit >= ROW_MIN_SCALE

        val timeWidth = textWidth(next.time, TIME, Typeface.DEFAULT_BOLD)
        val headFit = (inner - NAME_GAP) / (textWidth(next.name, NAME, nameFont(context)) + timeWidth)
        val widthFit = if (showRow) minOf(rowFit, headFit) else headFit

        val room = height - PANEL_PADDING - if (showRow) ROW_PADDING else 0f
        val least = NAME_HEIGHT + if (showRow) ROW_HEIGHT else 0f
        val fullFit = room / (least + DETAIL_HEIGHT)
        val streakFit = room / (least + DETAIL_HEIGHT + STREAK_HEIGHT)
        val showDetail = fullFit >= ROW_MIN_SCALE
        val showStreak = hasStreak && streakFit >= ROW_MIN_SCALE
        val heightFit = when {
            showStreak -> streakFit
            showDetail -> fullFit
            else -> room / least
        }
        val font = context.resources.configuration.fontScale
        val scale = minOf(font * MAX_GROWTH, widthFit, heightFit).coerceAtLeast(MIN_SCALE)
        return Fit(scale, inner - NAME_GAP - timeWidth * scale, showDetail, showStreak, showRow)
    }

    private fun textWidth(text: String, size: Float, font: Typeface): Float =
        Paint(Paint.ANTI_ALIAS_FLAG).apply { textSize = size; typeface = font }.measureText(text)

    /** The order of the day makes AM and PM clear in the row; the headline shows them in full. */
    private fun clock(e: Entry) = e.time.substringBefore(' ')

    /** The app's title font. The phone's own fonts fill in the scripts it does not have. */
    private fun nameFont(context: Context): Typeface = try {
        Typeface.createFromAsset(context.assets, "flutter_assets/assets/fonts/Amiri-Bold.ttf")
    } catch (e: RuntimeException) {
        Typeface.create(Typeface.SERIF, Typeface.BOLD)
    }

    /** The prayer name in white, on a box that has the same height for every name. */
    private fun nameImage(context: Context, name: String, fit: Fit): Bitmap {
        val density = context.resources.displayMetrics.density
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            typeface = nameFont(context)
            color = context.getColor(R.color.widget_on_panel)
            textSize = NAME * fit.scale * density
        }
        val height = NAME_HEIGHT * fit.scale * density
        val room = maxOf(fit.nameWidth * density, 1f)
        val wide = paint.measureText(name)
        if (wide > room) paint.textSize *= room / wide
        // Marks above the letters are taller in some scripts.
        val bounds = Rect().also { paint.getTextBounds(name, 0, name.length, it) }
        val above = height * NAME_BASELINE
        if (-bounds.top > above) paint.textSize *= above / -bounds.top
        val width = ceil(paint.measureText(name)).toInt().coerceAtLeast(1)
        val image = Bitmap.createBitmap(width, height.roundToInt().coerceAtLeast(1), Bitmap.Config.ARGB_8888)
        Canvas(image).drawText(name, 0f, above, paint)
        return image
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

        v.setViewVisibility(R.id.message, if (next == null) View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.panel, if (next == null) View.GONE else View.VISIBLE)
        if (next == null) {
            v.setViewVisibility(R.id.row, View.GONE)
            v.setTextViewText(R.id.message, d.labelOpen)
            return v
        }

        val day = d.entries.filter { it.day == next.day }
        val fit = fit(context, options, next, day, streak.isNotEmpty())
        v.setViewVisibility(R.id.detail, if (fit.showDetail) View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.streak, if (fit.showStreak) View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.row, if (fit.showRow) View.VISIBLE else View.GONE)
        v.setInt(R.id.panel, "setBackgroundResource", if (fit.showRow) R.drawable.widget_panel else R.drawable.widget_panel_full)

        v.setImageViewBitmap(R.id.next_name, nameImage(context, next.name, fit))
        v.setContentDescription(R.id.next_name, next.name)
        v.setText(R.id.next_time, next.time, TIME * fit.scale)
        // Puts the time on the same baseline as the name.
        val drop = NAME_HEIGHT * (1 - NAME_BASELINE) - TIME * TIME_DESCENT
        v.setViewPadding(R.id.next_time, 0, 0, 0, (drop * fit.scale * context.resources.displayMetrics.density).roundToInt())
        v.setText(R.id.streak, streak, 13f * fit.scale)
        v.setText(R.id.place, d.place, 14f * fit.scale)
        v.setTextViewTextSize(R.id.countdown, TypedValue.COMPLEX_UNIT_DIP, 14f * fit.scale)
        v.setChronometerCountDown(R.id.countdown, true)
        v.setChronometer(R.id.countdown, SystemClock.elapsedRealtime() + (next.at - now), d.countdownFormat, true)

        v.removeAllViews(R.id.row)
        day.forEachIndexed { i, e ->
            if (i > 0) v.addView(R.id.row, RemoteViews(context.packageName, R.layout.prayer_widget_gap))
            val layout = when {
                e.at == next.at -> R.layout.prayer_widget_cell_next
                e.at <= now -> R.layout.prayer_widget_cell_past
                else -> R.layout.prayer_widget_cell
            }
            val cell = RemoteViews(context.packageName, layout)
            cell.setText(R.id.cell_name, e.name, CELL_NAME * fit.scale)
            cell.setText(R.id.cell_time, clock(e), CELL_TIME * fit.scale)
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

        // Text sizes at normal font size, in dp.
        private const val NAME = 32f
        private const val TIME = 22f
        private const val CELL_NAME = 12f
        private const val CELL_TIME = 14f

        // Space the content of prayer_widget.xml needs at normal font size, in dp.
        private const val PADDING_X = 32f
        private const val PANEL_PADDING = 16f
        private const val ROW_PADDING = 20f
        private const val NAME_GAP = 12f
        private const val ROW_GAPS = 32f
        private const val NAME_HEIGHT = 44f
        private const val DETAIL_HEIGHT = 17f
        private const val STREAK_HEIGHT = 20f
        private const val ROW_HEIGHT = 35f

        private const val NAME_BASELINE = 0.68f // share of NAME_HEIGHT above the baseline
        private const val TIME_DESCENT = 0.24f // of Roboto, as a share of the text size
        private const val MAX_GROWTH = 1.3f
        private const val ROW_MIN_SCALE = 0.85f
        private const val MIN_SCALE = 0.75f
    }
}
