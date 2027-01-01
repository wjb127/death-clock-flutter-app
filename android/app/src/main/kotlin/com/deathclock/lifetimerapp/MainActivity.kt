package com.deathclock.lifetimerapp

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lifetimer/widget")
            .setMethodCallHandler { call, result ->
                val manager = AppWidgetManager.getInstance(this)
                val widget = ComponentName(this, LifeWidgetProvider::class.java)
                when (call.method) {
                    "refresh" -> {
                        LifeWidgetProvider.updateAll(this)
                        result.success(null)
                    }
                    "count" -> result.success(manager.getAppWidgetIds(widget).size)
                    "pin" -> result.success(
                        Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                            manager.isRequestPinAppWidgetSupported &&
                            manager.requestPinAppWidget(widget, null, null)
                    )
                    "takeOpened" -> {
                        val opened = intent?.getBooleanExtra(LifeWidgetProvider.EXTRA_FROM, false) ?: false
                        intent?.removeExtra(LifeWidgetProvider.EXTRA_FROM)
                        result.success(opened)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
