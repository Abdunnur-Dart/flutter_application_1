package com.cardwallet

import io.flutter.embedding.android.FlutterActivity
import com.cardwallet.security.SecurityPlugin

class MainActivity: FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(SecurityPlugin())
    }
}