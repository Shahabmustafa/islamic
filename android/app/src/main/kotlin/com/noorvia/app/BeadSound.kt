package com.noorvia.app

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Plays the click of a tasbih bead. Used by lib/core/bead_sound.dart. */
class BeadSound(private val context: Context) : MethodChannel.MethodCallHandler {
    private var pool: SoundPool? = null
    private var sound = 0

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "prepare" -> prepare(call.arguments as String)
                "play" -> {
                    prepare(call.arguments as String)
                    val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
                    // The media volume has no silent mode of its own.
                    if (audio.ringerMode == AudioManager.RINGER_MODE_NORMAL) {
                        pool?.play(sound, 1f, 1f, 1, 0, 1f)
                    }
                }
                else -> return result.notImplemented()
            }
            result.success(null)
        } catch (e: Exception) {
            result.error("playback", e.message, null)
        }
    }

    private fun prepare(asset: String) {
        if (pool != null) return
        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
        context.assets.openFd(key).use { file ->
            // SoundPool takes no audio focus, so a recitation keeps playing.
            val next = SoundPool.Builder()
                .setMaxStreams(4)
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
                .build()
            sound = next.load(file, 1)
            pool = next
        }
    }

    fun release() {
        pool?.release()
        pool = null
    }
}
