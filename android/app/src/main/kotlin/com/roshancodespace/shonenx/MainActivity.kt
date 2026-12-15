package com.roshancodespace.shonenx

import android.content.pm.ActivityInfo
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import com.discord.socialsdk.DiscordSocialSdkInit
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    companion object {
        init {
            System.loadLibrary("shonenx_discord_rpc")
        }
    }

    private val callbackHandler = Handler(Looper.getMainLooper())
    private var discordSocialChannel: MethodChannel? = null
    private var callbacksRunning = false
    private val callbackRunnable = object : Runnable {
        override fun run() {
            if (!callbacksRunning) return
            nativeDiscordRunCallbacks()
            callbackHandler.postDelayed(this, 50L)
        }
    }

    private external fun nativeDiscordInit(appId: Long)
    private external fun nativeDiscordAuthorize(appId: Long)
    private external fun nativeDiscordConnectWithToken(appId: Long, accessToken: String, tokenType: Int)
    private external fun nativeDiscordRunCallbacks()

    @Suppress("unused")
    fun onDiscordReady() {
        runOnUiThread {
            discordSocialChannel?.invokeMethod("onConnected", null)
        }
    }

    @Suppress("unused")
    fun onDiscordTokenReceived(accessToken: String, tokenType: Int) {
        getSharedPreferences("discord_social_sdk_prefs", MODE_PRIVATE)
            .edit()
            .putString("access_token", accessToken)
            .putInt("token_type", tokenType)
            .apply()
        runOnUiThread {
            discordSocialChannel?.invokeMethod("onConnected", null)
        }
    }
    private external fun nativeDiscordUpdatePresence(
        details: String?,
        state: String?,
        largeImage: String?,
        largeText: String?,
        smallImage: String?,
        smallText: String?,
        startTimestampSec: Long,
        endTimestampSec: Long,
        activityType: Int
    )
    private external fun nativeDiscordClearPresence()
    private external fun nativeDiscordDisconnect()
    private external fun nativeDiscordGetCurrentUser(): Array<String>?

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        DiscordSocialSdkInit.setEngineActivity(this)
    }

    override fun onStop() {
        nativeDiscordClearPresence()
        nativeDiscordRunCallbacks()
        super.onStop()
    }

    override fun onDestroy() {
        nativeDiscordClearPresence()
        nativeDiscordRunCallbacks()
        nativeDiscordDisconnect()
        callbacksRunning = false
        callbackHandler.removeCallbacks(callbackRunnable)
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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

        val socialChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.roshancodespace.shonenx/discord_social_sdk"
        )
        discordSocialChannel = socialChannel
        socialChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "init" -> {
                    val appIdStr = call.argument<String>("appId")
                    val appId = appIdStr?.toLongOrNull()
                    if (appId == null) {
                        result.error("INVALID_APP_ID", "Invalid Discord appId", null)
                        return@setMethodCallHandler
                    }
                    nativeDiscordInit(appId)
                    if (!callbacksRunning) {
                        callbacksRunning = true
                        callbackHandler.post(callbackRunnable)
                    }
                    result.success(null)
                }
                "getSavedToken" -> {
                    val token = getSharedPreferences("discord_social_sdk_prefs", MODE_PRIVATE)
                        .getString("access_token", null)
                    result.success(token)
                }
                "restoreSession" -> {
                    val appIdStr = call.argument<String>("appId")
                    val appId = appIdStr?.toLongOrNull()
                    val prefs = getSharedPreferences("discord_social_sdk_prefs", MODE_PRIVATE)
                    val token = prefs.getString("access_token", null)
                    val tokenType = prefs.getInt("token_type", 0)
                    if (appId != null && !token.isNullOrEmpty()) {
                        nativeDiscordConnectWithToken(appId, token, tokenType)
                        if (!callbacksRunning) {
                            callbacksRunning = true
                            callbackHandler.post(callbackRunnable)
                        }
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }
                "authorize" -> {
                    val appIdStr = call.argument<String>("appId")
                    val appId = appIdStr?.toLongOrNull()
                    if (appId == null) {
                        result.error("INVALID_APP_ID", "Invalid Discord appId", null)
                        return@setMethodCallHandler
                    }
                    nativeDiscordAuthorize(appId)
                    if (!callbacksRunning) {
                        callbacksRunning = true
                        callbackHandler.post(callbackRunnable)
                    }
                    result.success(null)
                }
                "updatePresence" -> {
                    nativeDiscordUpdatePresence(
                        call.argument<String>("details"),
                        call.argument<String>("state"),
                        call.argument<String>("largeImage"),
                        call.argument<String>("largeText"),
                        call.argument<String>("smallImage"),
                        call.argument<String>("smallText"),
                        (call.argument<Number>("startTimestampSec") ?: 0L).toLong(),
                        (call.argument<Number>("endTimestampSec") ?: 0L).toLong(),
                        (call.argument<Number>("activityType") ?: 3).toInt()
                    )
                    nativeDiscordRunCallbacks()
                    result.success(null)
                }
                "clearPresence" -> {
                    nativeDiscordClearPresence()
                    nativeDiscordRunCallbacks()
                    result.success(null)
                }
                "disconnect" -> {
                    callbacksRunning = false
                    callbackHandler.removeCallbacks(callbackRunnable)
                    getSharedPreferences("discord_social_sdk_prefs", MODE_PRIVATE)
                        .edit()
                        .clear()
                        .apply()
                    nativeDiscordDisconnect()
                    result.success(null)
                }
                "getCurrentUser" -> {
                    val user = nativeDiscordGetCurrentUser()
                    if (user == null) {
                        result.success(null)
                    } else {
                        result.success(
                            mapOf(
                                "username" to user[0],
                                "displayName" to user[1],
                                "avatarUrl" to user[2]
                            )
                        )
                    }
                }
                else -> result.notImplemented()
            }
        }
>>>>>>> 186ba121 (feat(discord): add Discord Social SDK OAuth2 RPC on Android)
    }
}
