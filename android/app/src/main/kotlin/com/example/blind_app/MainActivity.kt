package com.example.blind_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        AssetCopyChannel(applicationContext.assets).register(messenger)
        LiteModelChannel().register(messenger)
        WatchdogChannel(applicationContext).register(messenger)
        SignatureChannel().register(messenger)
        PositionChannel(applicationContext).register(messenger)
        ScreenChannel(window).register(messenger)
    }
}
