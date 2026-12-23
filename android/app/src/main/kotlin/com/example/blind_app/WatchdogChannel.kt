package com.example.blind_app

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.os.Bundle
import android.os.IBinder
import android.os.Message
import android.os.Messenger
import android.os.Handler
import android.os.Looper
import android.os.RemoteException
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// Tells the watchdog process that the app is alive
class WatchdogChannel(private val context: Context) {
    private val self = Messenger(Handler(Looper.getMainLooper()))
    private var service: Messenger? = null
    private var isBound = false
    private var waiting: Message? = null

    private val connection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName?, binder: IBinder?) {
            service = binder?.let(::Messenger)
            waiting?.let(::send)
            waiting = null
        }

        override fun onServiceDisconnected(name: ComponentName?) {
            service = null
        }
    }

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler { call, result ->
            when (call.method) {
                START_METHOD -> start(call)
                BEAT_METHOD -> send(Message.obtain(null, WatchdogProtocol.MSG_BEAT))
                SUSPEND_METHOD -> send(Message.obtain(null, WatchdogProtocol.MSG_SUSPEND))
                STOP_METHOD -> stop()
                else -> return@setMethodCallHandler result.notImplemented()
            }
            result.success(null)
        }
    }

    private fun start(call: MethodCall) {
        val message = Message.obtain(null, WatchdogProtocol.MSG_START)
        message.replyTo = self
        message.data = Bundle().apply {
            putLong(WatchdogProtocol.KEY_FIRST_MS, call.number(WatchdogProtocol.KEY_FIRST_MS))
            putLong(WatchdogProtocol.KEY_LIMIT_MS, call.number(WatchdogProtocol.KEY_LIMIT_MS))
            putString(WatchdogProtocol.KEY_TEXT, call.argument(WatchdogProtocol.KEY_TEXT))
            putString(WatchdogProtocol.KEY_LANGUAGE, call.argument(WatchdogProtocol.KEY_LANGUAGE))
        }
        if (service != null) return send(message)
        waiting = message
        val intent = Intent(context, WatchdogService::class.java)
        // started as well as bound so it outlives this process
        context.startService(intent)
        if (!isBound) isBound = context.bindService(intent, connection, Context.BIND_AUTO_CREATE)
    }

    private fun stop() {
        waiting = null
        send(Message.obtain(null, WatchdogProtocol.MSG_STOP))
        if (isBound) context.unbindService(connection)
        isBound = false
        service = null
    }

    private fun send(message: Message) {
        try {
            service?.send(message)
        } catch (_: RemoteException) {
            service = null
        }
    }

    private fun MethodCall.number(key: String) = requireNotNull(argument<Number>(key)).toLong()

    companion object {
        const val CHANNEL_NAME = "com.example.blind_app/watchdog"
        const val START_METHOD = "start"
        const val BEAT_METHOD = "beat"
        const val SUSPEND_METHOD = "suspend"
        const val STOP_METHOD = "stop"
    }
}
