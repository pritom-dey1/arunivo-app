package com.example.arunivo_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Prevent duplicate Activity launch when returning from another app (e.g. Gmail)
        // after opening the app directly from the Android APK installer.
        if (!isTaskRoot &&
            intent?.hasCategory(Intent.CATEGORY_LAUNCHER) == true &&
            intent?.action == Intent.ACTION_MAIN
        ) {
            finish()
            return
        }

        createNotificationChannels()
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return

        val manager = getSystemService(NotificationManager::class.java) ?: return

        val bloodChannel = NotificationChannel(
            "arunivo_blood_channel",
            "Blood Donation Alerts",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "Urgent blood requests and donor coordination alerts"
            enableVibration(true)
        }

        val appointmentChannel = NotificationChannel(
            "arunivo_appointment_channel",
            "New Patient Booking Alerts",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "Instant sound & vibration alerts when a patient books an appointment"
            enableVibration(true)
        }

        val appointmentSilentChannel = NotificationChannel(
            "arunivo_appointment_silent_channel",
            "New Patient Booking Alerts (Silent)",
            NotificationManager.IMPORTANCE_DEFAULT
        ).apply {
            description = "Silent booking notifications without sound or vibration"
            setSound(null, null)
            enableVibration(false)
        }

        manager.createNotificationChannel(bloodChannel)
        manager.createNotificationChannel(appointmentChannel)
        manager.createNotificationChannel(appointmentSilentChannel)
    }
}
