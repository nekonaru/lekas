package com.lekas.lekas

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        LekasPlatformChannel.register(this, flutterEngine.dartExecutor.binaryMessenger)
        LekasFileChannel.register(this, flutterEngine.dartExecutor.binaryMessenger)
        LekasBiometricChannel.register(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        LekasFileChannel.onActivityResult(requestCode, resultCode, data)
        LekasBiometricChannel.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        // A system picker or credential prompt still open when the activity
        // dies must not leave its Dart future pending forever.
        LekasFileChannel.onActivityDestroyed()
        LekasBiometricChannel.onActivityDestroyed()
        super.onDestroy()
    }
}
