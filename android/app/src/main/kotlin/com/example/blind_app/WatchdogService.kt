package com.example.blind_app

import android.app.Service
import android.content.Intent
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.Message
import android.os.Messenger
import android.os.RemoteException
import android.os.SystemClock

// Lives in its own process and warns the user when the app goes silent or
// dies while it watches the way. A phone that kills every process of the app
// also kills this one, nothing inside an app can prevent that.
class WatchdogService : Service() {
    private val handler = Handler(Looper.getMainLooper(), ::onMessage)
    private val messenger = Messenger(handler)
    private val state = HeartbeatState()
    private val check = Runnable { onCheck() }
    private var client: IBinder? = null
    private val onDeath = IBinder.DeathRecipient { handler.post(::onClientDied) }
    private lateinit var alarm: WatchdogAlarm

    override fun onCreate() {
        super.onCreate()
        alarm = WatchdogAlarm(this)
    }

    override fun onBind(intent: Intent): IBinder = messenger.binder

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int) = START_NOT_STICKY

    override fun onDestroy() {
        handler.removeCallbacks(check)
        alarm.release()
        super.onDestroy()
    }

    private fun onMessage(message: Message): Boolean {
        val now = SystemClock.elapsedRealtime()
        when (message.what) {
            WatchdogProtocol.MSG_START -> start(message, now)
            WatchdogProtocol.MSG_BEAT -> state.beat(now)
            WatchdogProtocol.MSG_SUSPEND -> state.suspend()
            WatchdogProtocol.MSG_STOP -> finish()
            else -> return false
        }
        return true
    }

    private fun start(message: Message, now: Long) {
        // an older stop may have ended the started state, without it the
        // service would end together with the app
        startService(Intent(this, WatchdogService::class.java))
        val data = message.data
        alarm.prepare(
            text = data.getString(WatchdogProtocol.KEY_TEXT).orEmpty(),
            language = data.getString(WatchdogProtocol.KEY_LANGUAGE).orEmpty(),
        )
        state.start(
            now,
            firstLimit = data.getLong(WatchdogProtocol.KEY_FIRST_MS),
            nextLimit = data.getLong(WatchdogProtocol.KEY_LIMIT_MS),
        )
        follow(message.replyTo?.binder)
        handler.removeCallbacks(check)
        handler.postDelayed(check, CHECK_EVERY_MS)
    }

    private fun follow(next: IBinder?) {
        client?.unlinkToDeath(onDeath, 0)
        client = next
        try {
            next?.linkToDeath(onDeath, 0)
        } catch (_: RemoteException) {
            onClientDied()
        }
    }

    private fun onCheck() {
        if (state.isOverdue(SystemClock.elapsedRealtime())) return raiseAlarm()
        handler.postDelayed(check, CHECK_EVERY_MS)
    }

    private fun onClientDied() {
        client = null
        if (state.isCutByDeath()) raiseAlarm() else finish()
    }

    private fun raiseAlarm() {
        state.stop()
        handler.removeCallbacks(check)
        alarm.raise(onDone = { handler.post(::stopSelf) })
    }

    private fun finish() {
        state.stop()
        handler.removeCallbacks(check)
        client?.unlinkToDeath(onDeath, 0)
        client = null
        stopSelf()
    }

    companion object {
        const val CHECK_EVERY_MS = 500L
    }
}
