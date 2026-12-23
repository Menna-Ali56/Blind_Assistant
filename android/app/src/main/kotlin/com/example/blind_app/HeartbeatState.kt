package com.example.blind_app

// Decides when the silence of the app is long enough for an alarm
// It knows nothing about Android so it can be tested alone
class HeartbeatState {
    private var limit = 0L
    private var deadline: Long? = null
    private var isWatching = false

    fun start(now: Long, firstLimit: Long, nextLimit: Long) {
        isWatching = true
        limit = nextLimit
        deadline = now + firstLimit
    }

    fun beat(now: Long) {
        if (isWatching) deadline = now + limit
    }

    // A paused feature is silent on purpose
    fun suspend() {
        deadline = null
    }

    fun stop() {
        isWatching = false
        deadline = null
    }

    fun isOverdue(now: Long): Boolean = deadline?.let { now > it } ?: false

    // True when the app died while it was still guarding the user
    fun isCutByDeath(): Boolean = isWatching && deadline != null
}
