package dev.lynomia.lynomia_hub_app

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.Context
import android.os.Build
import androidx.annotation.RequiresApi

/**
 * كيف انتهى التطبيق في فتحاته السابقة، من سجل النظام (أندرويد 11 فأحدث).
 *
 * يُعاد الرقم والسبب وحدهما: لا `description` (قد يحمل رسالة الاستثناء). والأثر
 * الخام يُسلَّم لـDart ليُنتقى منه الإطارات (lib/core/telemetry/native_crashes.dart).
 */
object ExitHistory {
    private const val MOST = 20
    private const val MOST_BYTES = 8 * 1024 * 1024

    /** نسخة هذه الفتحة: يحفظها النظام مع سجل خروجها، فتُعرف نسخة العطل ولو حُدّث التطبيق. */
    fun mark(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        try {
            val version =
                context.packageManager.getPackageInfo(context.packageName, 0).versionName ?: return
            manager(context).setProcessStateSummary(version.take(40).toByteArray())
        } catch (_: Exception) {
            // وسم يغيب ولا يمنع الإقلاع.
        }
    }

    fun list(context: Context): List<Map<String, Any?>> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return emptyList()
        return exits(context).mapNotNull { e ->
            val reason = reasonOf(e) ?: return@mapNotNull null
            mapOf(
                "id" to idOf(e),
                "reason" to reason,
                "at" to e.timestamp,
                "release" to e.processStateSummary?.toString(Charsets.UTF_8),
                "signal" to if (reason == "crash_native") e.status else null,
                "foreground" to isForeground(e),
                "rss_kb" to e.rss.takeIf { it > 0 },
            )
        }
    }

    fun trace(context: Context, id: String): ByteArray? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return null
        val e = exits(context).firstOrNull { idOf(it) == id } ?: return null
        if (e.reason == ApplicationExitInfo.REASON_ANR) return e.traceInputStream?.use(::mainThread)
        return e.traceInputStream?.use { input ->
            val out = java.io.ByteArrayOutputStream()
            val part = ByteArray(64 * 1024)
            while (true) {
                val n = input.read(part)
                if (n < 0) break
                // أكبر من المعقول: بلا إطارات، ولا تمتلئ الذاكرة به.
                if (out.size() + n > MOST_BYTES) return null
                out.write(part, 0, n)
            }
            out.toByteArray()
        }
    }

    /** خيط الواجهة وحده من نص قد يبلغ ميغابايت: يُقرأ سطراً سطراً ويُترك الباقي. */
    private fun mainThread(input: java.io.InputStream): ByteArray {
        val out = StringBuilder()
        input.bufferedReader().useLines { lines ->
            lines.dropWhile { !it.startsWith("\"main\" ") }
                .takeWhile { it.isNotBlank() }
                .take(200)
                .forEach { out.append(it.take(1000)).append('\n') }
        }
        return out.toString().toByteArray()
    }

    private fun manager(context: Context) =
        context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager

    @RequiresApi(Build.VERSION_CODES.R)
    private fun exits(context: Context): List<ApplicationExitInfo> =
        manager(context)
            .getHistoricalProcessExitReasons(context.packageName, 0, MOST)
            .filter { it.processName == context.packageName }

    @RequiresApi(Build.VERSION_CODES.R)
    private fun idOf(e: ApplicationExitInfo) = "${e.timestamp}-${e.pid}"

    @RequiresApi(Build.VERSION_CODES.R)
    private fun isForeground(e: ApplicationExitInfo) =
        e.importance <= ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND

    @RequiresApi(Build.VERSION_CODES.R)
    private fun reasonOf(e: ApplicationExitInfo): String? = when (e.reason) {
        ApplicationExitInfo.REASON_CRASH -> "crash"
        ApplicationExitInfo.REASON_CRASH_NATIVE -> "crash_native"
        ApplicationExitInfo.REASON_ANR -> "anr"
        // قتل تطبيق في الخلفية لأخذ ذاكرته عادة النظام لا عطل.
        ApplicationExitInfo.REASON_LOW_MEMORY -> if (isForeground(e)) "memory" else null
        else -> null
    }
}
