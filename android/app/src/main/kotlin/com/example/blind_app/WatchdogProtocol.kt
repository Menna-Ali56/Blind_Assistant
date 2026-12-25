package com.example.blind_app

// Words that the app process and the watchdog process share
object WatchdogProtocol {
    const val MSG_START = 1
    const val MSG_BEAT = 2
    const val MSG_SUSPEND = 3
    const val MSG_STOP = 4

    const val KEY_FIRST_MS = "firstMs"
    const val KEY_LIMIT_MS = "limitMs"
    const val KEY_TEXT = "text"
    const val KEY_LANGUAGE = "language"
}
