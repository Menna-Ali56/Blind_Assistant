package com.example.blind_app

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.ToneGenerator
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import java.util.Locale

// Tone, vibration and speech that need nothing from the app process
class WatchdogAlarm(private val context: Context) {
    private val handler = Handler(Looper.getMainLooper())
    private var speech: TextToSpeech? = null
    private var tone: ToneGenerator? = null
    private var canSpeak = false
    private var text = ""
    private var language = ""

    // The voice is opened early because it needs a moment to start
    fun prepare(text: String, language: String) {
        this.text = text
        this.language = language
        if (speech != null) return
        speech = TextToSpeech(context) { status -> canSpeak = status == TextToSpeech.SUCCESS }
    }

    fun raise(onDone: () -> Unit) {
        vibrate()
        playTone()
        handler.postDelayed({ speak(onDone) }, TONE_MS.toLong())
        // the service must end even when the voice never answers
        handler.postDelayed(onDone, GIVE_UP_MS)
    }

    fun release() {
        handler.removeCallbacksAndMessages(null)
        tone?.release()
        speech?.shutdown()
        tone = null
        speech = null
    }

    private fun speak(onDone: () -> Unit) {
        val voice = speech
        if (voice == null || !canSpeak) return
        voice.setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                .build(),
        )
        voice.setLanguage(Locale.forLanguageTag(language))
        voice.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
            override fun onStart(id: String?) = Unit

            override fun onDone(id: String?) = onDone()

            @Deprecated("Android still asks for it")
            override fun onError(id: String?) = onDone()
        })
        voice.speak(text, TextToSpeech.QUEUE_FLUSH, null, UTTERANCE_ID)
    }

    // A busy sound system can refuse the tone, the rest of the alarm goes on
    private fun playTone() {
        try {
            tone = ToneGenerator(AudioManager.STREAM_ALARM, ToneGenerator.MAX_VOLUME)
            tone?.startTone(ToneGenerator.TONE_CDMA_EMERGENCY_RINGBACK, TONE_MS)
        } catch (_: RuntimeException) {
            tone = null
        }
    }

    private fun vibrate() {
        val vibrator = context.getSystemService(Vibrator::class.java) ?: return
        vibrator.vibrate(VibrationEffect.createWaveform(VIBRATION_MS, NO_REPEAT))
    }

    companion object {
        const val TONE_MS = 1200
        const val GIVE_UP_MS = 15000L
        const val NO_REPEAT = -1
        const val UTTERANCE_ID = "watchdog"
        val VIBRATION_MS = longArrayOf(0, 500, 200, 500, 200, 800)
    }
}
