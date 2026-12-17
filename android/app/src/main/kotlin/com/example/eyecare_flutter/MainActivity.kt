
package com.example.eyecare_flutter

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

class MainActivity : FlutterActivity() {

    private val CHANNEL = "eyecare/usage_access"

    // Paket aplikasi yang tidak dihitung sebagai penggunaan pengguna.
    private val ignoredPackages = setOf(
        "com.google.android.apps.nexuslauncher"
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "hasUsageAccess" -> {
                    result.success(checkUsageAccess())
                }

                "openUsageAccessSettings" -> {
                    try {
                        startActivity(
                            Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.error(
                            "SETTINGS_ERROR",
                            "Tidak dapat membuka pengaturan Usage Access.",
                            e.message
                        )
                    }
                }

                "getTodayUsageStats" -> {
                    if (!checkUsageAccess()) {
                        result.error(
                            "NO_USAGE_ACCESS",
                            "Izin Usage Access belum diberikan.",
                            null
                        )
                    } else {
                        try {
                            result.success(getTodayUsageStats())
                        } catch (e: Exception) {
                            result.error(
                                "USAGE_ERROR",
                                "Gagal membaca statistik penggunaan aplikasi.",
                                e.message
                            )
                        }
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun checkUsageAccess(): Boolean {
        val appOps = getSystemService(
            Context.APP_OPS_SERVICE
        ) as AppOpsManager

        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        }

        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun getTodayUsageStats(): Map<String, Any> {
        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)

        val startTime = calendar.timeInMillis
        val endTime = System.currentTimeMillis()

        val usageManager = getSystemService(
            Context.USAGE_STATS_SERVICE
        ) as UsageStatsManager

        val usageStats = usageManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            startTime,
            endTime
        )

        // Gabungkan durasi berdasarkan package name.
        val usageByPackage = mutableMapOf<String, Long>()

        for (stat in usageStats) {
            val appPackage = stat.packageName

            if (appPackage == packageName) continue
            if (appPackage in ignoredPackages) continue

            val seconds = stat.totalTimeInForeground / 1000L

            if (seconds <= 0L) continue

            usageByPackage[appPackage] =
                (usageByPackage[appPackage] ?: 0L) + seconds
        }

        // Hitung jumlah aplikasi dibuka.
        val launchCounts = mutableMapOf<String, Int>()

        val events = usageManager.queryEvents(
            startTime,
            endTime
        )

        val event = UsageEvents.Event()

        while (events.hasNextEvent()) {
            events.getNextEvent(event)

            val isAppOpened =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    event.eventType ==
                        UsageEvents.Event.ACTIVITY_RESUMED
                } else {
                    @Suppress("DEPRECATION")
                    event.eventType ==
                        UsageEvents.Event.MOVE_TO_FOREGROUND
                }

            val appPackage = event.packageName

            if (
                isAppOpened &&
                appPackage != packageName &&
                appPackage !in ignoredPackages
            ) {
                launchCounts[appPackage] =
                    (launchCounts[appPackage] ?: 0) + 1
            }
        }

        // Bentuk data aplikasi untuk dikirim ke Laravel.
        val apps = mutableListOf<Map<String, Any>>()
        var totalSeconds = 0L

        for ((appPackage, seconds) in usageByPackage) {
            val appName = try {
                val appInfo = packageManager.getApplicationInfo(
                    appPackage,
                    0
                )

                packageManager.getApplicationLabel(appInfo).toString()
            } catch (e: PackageManager.NameNotFoundException) {
                appPackage
            }

            apps.add(
                mapOf(
                    "app_name" to appName,
                    "package_name" to appPackage,
                    "usage_seconds" to seconds,
                    "launch_count" to (launchCounts[appPackage] ?: 0)
                )
            )

            totalSeconds += seconds
        }

        // Urutkan dari penggunaan terbesar.
        apps.sortByDescending {
            it["usage_seconds"] as Long
        }

        val dateFormat = SimpleDateFormat(
            "yyyy-MM-dd",
            Locale.US
        )

        return mapOf(
            "record_date" to dateFormat.format(Date()),
            "total_seconds" to totalSeconds,
            "app_count" to apps.size,
            "app_usage_records" to apps
        )
    }
}
