package app.justnumbers.justnumbers

import android.content.Context
import android.net.wifi.WifiManager
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val CAPTURE_PROTECTION_CHANNEL =
            "app.justnumbers/screen_capture_protection"
        private const val MULTICAST_LOCK_CHANNEL = "app.justnumbers/multicast_lock"
    }

    private var multicastLock: WifiManager.MulticastLock? = null

    override fun onDestroy() {
        releaseMulticastLock()
        super.onDestroy()
    }

    private fun acquireMulticastLock() {
        val lock = multicastLock ?: (applicationContext
            .getSystemService(Context.WIFI_SERVICE) as WifiManager)
            .createMulticastLock("justnumbers-sync")
            .also { multicastLock = it }
        // Counted: a new sync session can start before the last one has closed.
        lock.acquire()
    }

    private fun releaseMulticastLock(all: Boolean = true) {
        val lock = multicastLock ?: return
        while (lock.isHeld) {
            lock.release()
            if (!all) return
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Protect the first frame. Dart applies the persisted user choice once
        // the encrypted local security configuration has loaded.
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CAPTURE_PROTECTION_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method != "setEnabled") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val enabled = call.arguments as? Boolean
            if (enabled == null) {
                result.error("INVALID_ARGUMENT", "Expected a Boolean value.", null)
                return@setMethodCallHandler
            }
            if (enabled) {
                window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
                window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
            result.success(true)
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            MULTICAST_LOCK_CHANNEL,
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "acquire" -> acquireMulticastLock()
                    "release" -> releaseMulticastLock(all = false)
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                result.success(null)
            } catch (error: RuntimeException) {
                result.error("MULTICAST_LOCK", error.message, null)
            }
        }
    }
}
