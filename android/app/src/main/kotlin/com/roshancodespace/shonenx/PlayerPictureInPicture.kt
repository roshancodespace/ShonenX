package com.roshancodespace.shonenx

import android.app.KeyguardManager
import android.app.PictureInPictureParams
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.PowerManager
import android.util.Rational
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

internal class PlayerPictureInPicture(
    private val activity: MainActivity,
    messenger: BinaryMessenger
) : EventChannel.StreamHandler {
    private val methods = MethodChannel(messenger, "shonenx/player_pip")
    private val events = EventChannel(messenger, "shonenx/player_pip/events")
    private val power = activity.getSystemService(PowerManager::class.java)
    private val keyguard = activity.getSystemService(KeyguardManager::class.java)
    private var sink: EventChannel.EventSink? = null
    private var autoEnter = false

    private val supported: Boolean
        get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            activity.packageManager.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)

    private val screenReady: Boolean
        get() = power.isInteractive && (!keyguard.isKeyguardLocked || activity.hasWindowFocus())

    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val ready = intent.action != Intent.ACTION_SCREEN_OFF && screenReady
            if (!ready) setAutomatic(false)
            publishState(ready)
        }
    }

    init {
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            activity.registerReceiver(screenReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            activity.registerReceiver(screenReceiver, filter)
        }
        events.setStreamHandler(this)
        methods.setMethodCallHandler { call, result ->
            when (call.method) {
                "setAutomatic" -> {
                    setAutomatic(call.arguments == true)
                    result.success(null)
                }
                "enter" -> result.success(enter())
                else -> result.notImplemented()
            }
        }
    }

    private fun setAutomatic(enabled: Boolean) {
        autoEnter = enabled && supported && screenReady
        if (supported && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            activity.setPictureInPictureParams(params())
        }
    }

    private fun params(): PictureInPictureParams {
        val builder = PictureInPictureParams.Builder().setAspectRatio(Rational(16, 9))
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setAutoEnterEnabled(autoEnter)
        }
        return builder.build()
    }

    private fun enter(): Boolean {
        if (!supported || !screenReady) return false
        return try {
            activity.enterPictureInPictureMode(params())
        } catch (_: IllegalStateException) {
            false
        }
    }

    fun onUserLeaveHint() {
        if (autoEnter && Build.VERSION.SDK_INT < Build.VERSION_CODES.S) enter()
    }

    fun publishState(ready: Boolean = screenReady) {
        sink?.success(mapOf(
            "inPip" to (supported && activity.isInPictureInPictureMode),
            "screenReady" to ready
        ))
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        publishState()
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        setAutomatic(false)
    }

    fun dispose() {
        setAutomatic(false)
        activity.unregisterReceiver(screenReceiver)
        methods.setMethodCallHandler(null)
        events.setStreamHandler(null)
        sink = null
    }
}
