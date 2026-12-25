package com.example.blind_app

import android.annotation.SuppressLint
import android.content.Context
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel

// Sends the phone position only while the walking screen listens
class PositionChannel(private val context: Context) : EventChannel.StreamHandler, LocationListener {
    private val manager: LocationManager?
        get() = context.getSystemService(Context.LOCATION_SERVICE) as? LocationManager
    private var sink: EventChannel.EventSink? = null

    fun register(messenger: BinaryMessenger) {
        EventChannel(messenger, CHANNEL_NAME).setStreamHandler(this)
    }

    // The app asks for the permission first and a refusal ends here as an error
    @SuppressLint("MissingPermission")
    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        try {
            manager!!.requestLocationUpdates(
                LocationManager.GPS_PROVIDER, INTERVAL_MS, 0f, this, Looper.getMainLooper(),
            )
        } catch (error: Exception) {
            events.error(ERROR_CODE, error.javaClass.simpleName, null)
        }
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        manager?.removeUpdates(this)
    }

    override fun onLocationChanged(location: Location) {
        // A position without an accuracy cannot be trusted to guide a person
        if (!location.hasAccuracy()) return
        sink?.success(
            mapOf(
                "latitude" to location.latitude,
                "longitude" to location.longitude,
                "accuracy" to location.accuracy.toDouble(),
            ),
        )
    }

    // Older phones call these and crash when they are missing
    override fun onProviderEnabled(provider: String) = Unit

    override fun onProviderDisabled(provider: String) = Unit

    @Deprecated("Called only by old phones")
    override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) = Unit

    companion object {
        const val CHANNEL_NAME = "com.example.blind_app/position"
        private const val ERROR_CODE = "position"
        private const val INTERVAL_MS = 1000L
    }
}
