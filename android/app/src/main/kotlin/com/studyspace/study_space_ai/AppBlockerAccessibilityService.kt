package com.studyspace.study_space_ai

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.content.SharedPreferences
import android.view.accessibility.AccessibilityEvent
import android.widget.Toast

class AppBlockerAccessibilityService : AccessibilityService() {

    private lateinit var prefs: SharedPreferences

    override fun onServiceConnected() {
        super.onServiceConnected()
        prefs = getSharedPreferences("AppBlockerPrefs", MODE_PRIVATE)
        val packageNamesStr = prefs.getString("packages", "")
        if (packageNamesStr.isNullOrEmpty()) {
            Toast.makeText(this, "StudySpace App Blocker Enabled", Toast.LENGTH_SHORT).show()
        }
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.packageName == null) return

        if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            val packageName = event.packageName.toString()

            val blockedPackagesStr = prefs.getString("packages", "")
            if (blockedPackagesStr.isNullOrEmpty()) return

            val blockedPackages = blockedPackagesStr.split(",")

            if (blockedPackages.contains(packageName)) {
                // Return user to home screen if an app is blocked
                val homeIntent = Intent(Intent.ACTION_MAIN)
                homeIntent.addCategory(Intent.CATEGORY_HOME)
                homeIntent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
                startActivity(homeIntent)
                Toast.makeText(this, "StudySpace: $packageName is blocked!", Toast.LENGTH_SHORT).show()
            }
        }
    }

    override fun onInterrupt() {
        // Required, nothing to do
    }
}
