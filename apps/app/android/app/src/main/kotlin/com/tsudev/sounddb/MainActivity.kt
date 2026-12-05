package com.tsudev.sounddb

import android.content.Context
import android.content.Intent
import android.net.wifi.WifiManager
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Tsu Link: Android lọc gói multicast trên Wi-Fi nếu không giữ MulticastLock ⇒ khám phá không thấy máy nào. Chỉ giữ
    // khi màn Đồng bộ thiết bị mở (LOCAL_SYNC L4), nhả khi rời màn/huỷ activity.
    private var multicastLock: WifiManager.MulticastLock? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // QA-10: quyền micro bị từ chối "không hỏi lại" ⇒ mở trang thông tin ứng dụng để người dùng tự cấp quyền.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.tsudev.sounddb/system").setMethodCallHandler { call, result ->
            when (call.method) {
                "openAppSettings" -> {
                    val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    result.success(null)
                }
                "acquireMulticast" -> {
                    if (multicastLock == null) {
                        val wifi = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
                        multicastLock = wifi.createMulticastLock("sounddb-tsulink").apply {
                            setReferenceCounted(false)
                            acquire()
                        }
                    }
                    result.success(null)
                }
                "releaseMulticast" -> {
                    multicastLock?.release()
                    multicastLock = null
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        multicastLock?.release()
        multicastLock = null
        super.onDestroy()
    }
}
