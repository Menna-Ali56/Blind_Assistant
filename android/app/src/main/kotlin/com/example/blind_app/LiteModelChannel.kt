package com.example.blind_app

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

// Runs the small detector on one background thread so calls never overlap
class LiteModelChannel {
    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var model: LiteModel? = null

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler { call, result ->
            when (call.method) {
                OPEN_METHOD -> answer(result) { open(call) }
                RUN_METHOD -> answer(result) { run(call) }
                CLOSE_METHOD -> answer(result) { close() }
                else -> result.notImplemented()
            }
        }
    }

    private fun answer(result: MethodChannel.Result, work: () -> Any?) {
        executor.execute {
            try {
                val value = work()
                mainHandler.post { result.success(value) }
            } catch (error: Exception) {
                mainHandler.post { result.error(ERR_FAILED, error.message, null) }
            }
        }
    }

    private fun open(call: MethodCall): Any? {
        close()
        model = LiteModel(
            path = requireNotNull(call.argument<String>(ARG_PATH)),
            threads = requireNotNull(call.argument<Int>(ARG_THREADS)),
        )
        return null
    }

    private fun run(call: MethodCall): Any {
        val found = checkNotNull(model).run(
            pixels = requireNotNull(call.argument<ByteArray>(ARG_PIXELS)),
            minScore = requireNotNull(call.argument<Double>(ARG_MIN_SCORE)).toFloat(),
        )
        return mapOf(
            KEY_ROWS to found.rows,
            KEY_LABELS to found.labels,
            KEY_SCORES to found.scores,
            KEY_BOXES to found.boxes,
        )
    }

    private fun close(): Any? {
        model?.close()
        model = null
        return null
    }

    companion object {
        const val CHANNEL_NAME = "com.example.blind_app/lite_model"
        const val OPEN_METHOD = "open"
        const val RUN_METHOD = "run"
        const val CLOSE_METHOD = "close"
        const val ARG_PATH = "path"
        const val ARG_THREADS = "threads"
        const val ARG_PIXELS = "pixels"
        const val ARG_MIN_SCORE = "minScore"
        const val KEY_ROWS = "rows"
        const val KEY_LABELS = "labels"
        const val KEY_SCORES = "scores"
        const val KEY_BOXES = "boxes"
        const val ERR_FAILED = "lite_model_failed"
    }
}
