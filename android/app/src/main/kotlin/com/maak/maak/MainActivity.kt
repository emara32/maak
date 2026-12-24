package com.maak.maak

import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var voice: TextToSpeech? = null
    private var ready = false

    /** What to say once the voice has started. */
    private var waiting: (() -> Unit)? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "maak/voice")
            .setMethodCallHandler { call, result ->
                if (call.method == "speak") {
                    speak(
                        call.argument<String>("text").orEmpty(),
                        call.argument<String>("language") ?: "en",
                        (call.argument<Double>("rate") ?: 1.0).toFloat(),
                    )
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun speak(text: String, language: String, rate: Float) {
        val say = {
            voice?.apply {
                setLanguage(Locale.forLanguageTag(language))
                setSpeechRate(rate)
                speak(text, TextToSpeech.QUEUE_FLUSH, null, "maak")
            }
            Unit
        }
        if (ready) {
            say()
            return
        }
        waiting = say
        if (voice == null) {
            voice = TextToSpeech(applicationContext) { status ->
                ready = status == TextToSpeech.SUCCESS
                if (ready) waiting?.invoke()
                waiting = null
            }
        }
    }

    override fun onDestroy() {
        voice?.shutdown()
        voice = null
        super.onDestroy()
    }
}
