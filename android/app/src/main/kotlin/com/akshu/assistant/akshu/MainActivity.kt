package com.akshu.assistant.akshu

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val ICON_CHANNEL = "com.akshu.assistant/app_icon"
    private val SYSTEM_CHANNEL = "com.akshu.assistant/system"
    private val LAUNCHER_CHANNEL = "com.akshu.assistant/app_launcher"
    private val ASSISTANT_CHANNEL = "com.akshu.assistant/assist"

    private var assistantChannel: MethodChannel? = null
    private var isAssistantTrigger = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Allow app to display over lockscreen and turn screen on when summoned by Assistant gesture/button
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
            )
        }

        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        if (intent == null) return
        val action = intent.action
        val isAssistantExtra = intent.getBooleanExtra("assistant_trigger", false)

        if (action == Intent.ACTION_ASSIST ||
            action == Intent.ACTION_VOICE_COMMAND ||
            isAssistantExtra
        ) {
            isAssistantTrigger = true
            assistantChannel?.invokeMethod("onAssistantTrigger", null)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Assistant Channel
        assistantChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ASSISTANT_CHANNEL)
        assistantChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "checkAssistantTrigger" -> {
                    val wasTriggered = isAssistantTrigger
                    isAssistantTrigger = false
                    result.success(wasTriggered)
                }
                "startWakeService" -> result.success(true)
                "stopWakeService" -> result.success(true)
                "pauseWakeAudio" -> result.success(true)
                "resumeWakeAudio" -> result.success(true)
                "isWakeServiceRunning" -> result.success(false)
                else -> result.notImplemented()
            }
        }

        // App Icon Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ICON_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "changeIcon" -> result.success(true)
                "getCurrentIcon" -> result.success("default")
                else -> result.notImplemented()
            }
        }

        // App Launcher Channel - Open any app on device
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LAUNCHER_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "launchApp" -> {
                    val appQuery = (call.argument<String>("query") ?: "").lowercase().trim()
                    val success = launchAppByNameOrPackage(appQuery)
                    result.success(success)
                }
                "openAction" -> {
                    val actionType = call.argument<String>("action") ?: ""
                    val query = call.argument<String>("query") ?: ""
                    val success = executeSystemAction(actionType, query)
                    result.success(success)
                }
                else -> result.notImplemented()
            }
        }

        // System Overlays & Permissions Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SYSTEM_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestOverlayPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        try {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            )
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                        } catch (e: Exception) {
                            val fallbackIntent = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION)
                            fallbackIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(fallbackIntent)
                        }
                        result.success(true)
                    } else {
                        result.success(true)
                    }
                }
                "hasOverlayPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        result.success(Settings.canDrawOverlays(context))
                    } else {
                        result.success(true)
                    }
                }
                "hasRecordAudioPermission" -> {
                    val granted = androidx.core.content.ContextCompat.checkSelfPermission(
                        context,
                        android.Manifest.permission.RECORD_AUDIO
                    ) == PackageManager.PERMISSION_GRANTED
                    result.success(granted)
                }
                "requestRecordAudioPermission" -> {
                    androidx.core.app.ActivityCompat.requestPermissions(
                        this,
                        arrayOf(android.Manifest.permission.RECORD_AUDIO),
                        2001
                    )
                    result.success(true)
                }
                "openDefaultAssistantSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_VOICE_INPUT_SETTINGS)
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        try {
                            val fallbackIntent = Intent(Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS)
                            fallbackIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(fallbackIntent)
                            result.success(true)
                        } catch (e2: Exception) {
                            result.success(false)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }

        if (isAssistantTrigger) {
            assistantChannel?.invokeMethod("onAssistantTrigger", null)
        }
    }

    private fun launchAppByNameOrPackage(name: String): Boolean {
        try {
            val pm = context.packageManager

            // Known direct package mappings for fast instant launch
            val commonMap = mapOf(
                "free fire" to "com.dts.freefiremax",
                "freefire" to "com.dts.freefiremax",
                "free fire max" to "com.dts.freefiremax",
                "ff" to "com.dts.freefiremax",
                "whatsapp" to "com.whatsapp",
                "youtube" to "com.google.android.youtube",
                "instagram" to "com.instagram.android",
                "facebook" to "com.facebook.katana",
                "snapchat" to "com.snapchat.android",
                "gmail" to "com.google.android.gm",
                "google" to "com.google.android.googlequicksearchbox",
                "chrome" to "com.android.chrome",
                "settings" to "com.android.settings",
                "camera" to "com.oplus.camera",
                "calculator" to "com.coloros.calculator",
                "phone" to "com.google.android.dialer",
                "dialer" to "com.google.android.dialer",
                "spotify" to "com.spotify.music",
                "gpay" to "com.google.android.apps.nbu.paisa.user",
                "google pay" to "com.google.android.apps.nbu.paisa.user",
                "phonepe" to "com.phonepe.app",
                "paytm" to "net.one97.paytm",
                "bhim" to "in.org.npci.upiapp",
                "cred" to "com.dreamplug.androidapp"
            )

            // Direct check in common map
            for ((key, pkg) in commonMap) {
                if (name.contains(key)) {
                    var intent = pm.getLaunchIntentForPackage(pkg)
                    if (intent == null && key.contains("free fire")) {
                        intent = pm.getLaunchIntentForPackage("com.dts.freefireth")
                    }
                    if (intent != null) {
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        return true
                    }
                }
            }

            // General search across all installed apps
            val installedApps = pm.getInstalledApplications(PackageManager.GET_META_DATA)
            for (app in installedApps) {
                val label = pm.getApplicationLabel(app).toString().lowercase()
                if (label.contains(name) || name.contains(label)) {
                    val intent = pm.getLaunchIntentForPackage(app.packageName)
                    if (intent != null) {
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        return true
                    }
                }
            }
            return false
        } catch (e: Exception) {
            e.printStackTrace()
            return false
        }
    }

    private fun executeSystemAction(action: String, query: String): Boolean {
        try {
            when (action.lowercase()) {
                "camera" -> {
                    val intent = Intent(android.provider.MediaStore.ACTION_IMAGE_CAPTURE)
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    return true
                }
                "dial" -> {
                    val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:$query"))
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    return true
                }
                "search" -> {
                    val intent = Intent(Intent.ACTION_WEB_SEARCH)
                    intent.putExtra(android.app.SearchManager.QUERY, query)
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    return true
                }
                "youtube_search" -> {
                    val intent = Intent(Intent.ACTION_SEARCH)
                    intent.setPackage("com.google.android.youtube")
                    intent.putExtra("query", query)
                    intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    startActivity(intent)
                    return true
                }
                "upi", "url" -> {
                    val uri = Uri.parse(query)
                    val intent = Intent(Intent.ACTION_VIEW, uri)
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    return true
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
        return false
    }
}
