package com.example.testing_project

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Plays a prayer alert recording inside the app. Used by lib/core/takbir_preview.dart. */
class TakbirPreview(private val context: Context) : MethodChannel.MethodCallHandler {
    private var player: MediaPlayer? = null

    /** Answered when the recording ends, so that the app can show it as playing until then. */
    private var pending: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "play" -> play(call.arguments as String, result)
            "stop" -> {
                stop()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun play(voice: String, result: MethodChannel.Result) {
        stop()
        val p = MediaPlayer()
        try {
            // The media volume, so that it can be heard while the phone is on silent.
            p.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build(),
            )
            p.setDataSource(context, PrayerAlarms.soundUri(context, voice))
            p.setOnCompletionListener { stop() }
            p.setOnErrorListener { _, what, _ ->
                pending?.error("playback", "MediaPlayer error $what", null)
                pending = null
                stop()
                true
            }
            p.prepare()
            p.start()
        } catch (e: Exception) {
            p.release()
            result.error("playback", e.message, null)
            return
        }
        player = p
        pending = result
    }

    fun stop() {
        player?.release()
        player = null
        pending?.success(null)
        pending = null
    }
}
