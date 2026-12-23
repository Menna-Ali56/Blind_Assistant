package com.example.blind_app

import android.view.Window
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

// Keeps the screen on while the app asks for it and only while it is open
class ScreenChannel(private val window: Window) {
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler { call, result ->
            if (call.method != KEEP_ON_METHOD) return@setMethodCallHandler result.notImplemented()
            if (call.arguments == true) {
                window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            } else {
                window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            }
            result.success(null)
        }
    }

    companion object {
        const val CHANNEL_NAME = "com.example.blind_app/screen"
        const val KEEP_ON_METHOD = "keepScreenOn"
    }
}
