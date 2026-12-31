package dev.lynomia.lynomia_hub_app

import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// local_auth يتطلب FragmentActivity: مع FlutterActivity يفشل قفل البصمة وقت
// التشغيل على Android (حارسه: test/governance_test.dart).
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // قناة الإشعار التي يسمّيها الخادم (PushService::ANDROID_CHANNEL) — عند كل
        // إقلاع: الإنشاء متكرّر بلا أثر ويحدّث الاسم/الوصف بلغة الجهاز الحالية.
        NotificationChannels.ensureDefault(this)
    }

    // خرج صاحب الحساب: إشعاراته لا تبقى معروضة لمن يمسك الجهاز بعده.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lynomia/notifications")
            .setMethodCallHandler { call, result ->
                if (call.method == "clearDelivered") {
                    NotificationChannels.clearDelivered(this)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
