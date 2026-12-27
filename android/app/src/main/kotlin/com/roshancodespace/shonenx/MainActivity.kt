package com.roshancodespace.shonenx

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.pm.ActivityInfo
import android.content.res.Configuration
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var playerPip: PlayerPictureInPicture? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        playerPip = PlayerPictureInPicture(this, flutterEngine.dartExecutor.binaryMessenger)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.roshancodespace.shonenx/orientation"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "setSensorLandscape" -> {
                    requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE
                    result.success(null)
                }
                "setPortrait" -> {
                    requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
                    result.success(null)
                }
                "reset" -> {
                    requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.roshancodespace.shonenx/diagnostics"
        ).setMethodCallHandler { call, result ->
            if (call.method != "previousExit") {
                result.notImplemented()
            } else {
                try {
                    result.success(previousExit())
                } catch (e: Exception) {
                    result.error("EXIT_INFO_FAILED", e.message, null)
                }
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.roshancodespace.shonenx/content_uri"
        ).setMethodCallHandler { call, result ->
            if (call.method == "readBytes") {
                val uriStr = call.argument<String>("uri")
                if (uriStr.isNullOrEmpty()) {
                    result.error("INVALID_URI", "URI is null or empty", null)
                    return@setMethodCallHandler
                }
                try {
                    val bytes = contentResolver.openInputStream(Uri.parse(uriStr))?.use {
                        it.readBytes()
                    }
                    result.success(bytes)
                } catch (e: Exception) {
                    result.error("READ_FAILED", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun previousExit(): Map<String, Any>? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return null
        val manager = getSystemService(ActivityManager::class.java) ?: return null
        val exit = manager.getHistoricalProcessExitReasons(packageName, 0, 10)
            .firstOrNull { it.processName == packageName } ?: return null
        val reason = when (exit.reason) {
            ApplicationExitInfo.REASON_LOW_MEMORY -> "low memory"
            ApplicationExitInfo.REASON_CRASH -> "Java crash"
            ApplicationExitInfo.REASON_CRASH_NATIVE -> "native crash"
            ApplicationExitInfo.REASON_ANR -> "ANR"
            ApplicationExitInfo.REASON_SIGNALED -> "signal"
            ApplicationExitInfo.REASON_USER_REQUESTED -> "user requested"
            else -> "other"
        }
        return mapOf(
            "timestamp" to exit.timestamp,
            "reason" to reason,
            "reasonCode" to exit.reason,
            "status" to exit.status,
            "pssKb" to exit.pss,
            "rssKb" to exit.rss
        )
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        playerPip?.onUserLeaveHint()
    }

    override fun onPictureInPictureModeChanged(inPip: Boolean, newConfig: Configuration) {
        super.onPictureInPictureModeChanged(inPip, newConfig)
        playerPip?.publishState()
    }

    override fun onResume() {
        super.onResume()
        playerPip?.publishState()
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) playerPip?.publishState()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        playerPip?.dispose()
        playerPip = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
