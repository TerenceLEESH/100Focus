package com.hundredfocus.app

import android.content.Intent
import com.hundredfocus.app.lock.FocusMonitorService
import com.hundredfocus.app.lock.FocusShieldPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(FocusShieldPlugin())
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (intent.getBooleanExtra(FocusMonitorService.EXTRA_PULLED_BACK, false)) {
            val from = intent.getStringExtra(FocusMonitorService.EXTRA_FROM_PACKAGE)
                ?: "another app"
            FocusShieldPlugin.emitPulledBack(from)
        }
    }
}
