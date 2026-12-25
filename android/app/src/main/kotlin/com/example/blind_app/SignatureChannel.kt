package com.example.blind_app

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

class SignatureChannel {
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler { call, result ->
            if (call.method != VERIFY_METHOD) return@setMethodCallHandler result.notImplemented()
            val key = call.argument<ByteArray>("publicKey")
            val data = call.argument<ByteArray>("data")
            val signature = call.argument<ByteArray>("signature")
            result.success(
                key != null && data != null && signature != null &&
                    ModelSignature.isValid(key, data, signature),
            )
        }
    }

    companion object {
        const val CHANNEL_NAME = "com.example.blind_app/signature"
        const val VERIFY_METHOD = "verify"
    }
}
