package com.studyspace.study_space_ai

import android.content.Context
import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.accessibilityservice.AccessibilityServiceInfo
import android.view.accessibility.AccessibilityManager

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.antistudyspace/app_blocker"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startBlocking" -> {
                    val packages = call.argument<List<String>>("packages")
                    if (packages != null) {
                        val prefs = getSharedPreferences("AppBlockerPrefs", Context.MODE_PRIVATE)
                        prefs.edit().putString("packages", packages.joinToString(",")).apply()
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGS", "Packages list cannot be null", null)
                    }
                }
                "stopBlocking" -> {
                    val prefs = getSharedPreferences("AppBlockerPrefs", Context.MODE_PRIVATE)
                    prefs.edit().putString("packages", "").apply()
                    result.success(true)
                }
                "isServiceEnabled" -> {
                    result.success(isAccessibilityServiceEnabled())
                }
                "openAccessibilitySettings" -> {
                    val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    startActivity(intent)
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val am = getSystemService(Context.ACCESSIBILITY_SERVICE) as AccessibilityManager
        val enabledServices = am.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_GENERIC)
        for (service in enabledServices) {
            if (service.id.contains("AppBlockerAccessibilityService")) {
                return true
            }
        }
        return false
    }
}
