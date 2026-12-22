package app.stillset.stillset

import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// A FragmentActivity, so Health Connect can show its permission screen.
class MainActivity : FlutterFragmentActivity() {
    // Health Connect opens the app to show why it asks for access: start on
    // the privacy policy instead of the home screen.
    override fun getInitialRoute(): String? = when (intent?.action) {
        "androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE",
        "android.intent.action.VIEW_PERMISSION_USAGE" -> "/privacy"
        else -> super.getInitialRoute()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.stillset/vibration")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "vibrate" -> result.success(
                        vibrate(call.argument<Int>("ms") ?: 300, call.argument<String>("usage") ?: "media"),
                    )
                    else -> result.notImplemented()
                }
            }
    }

    private fun vibrator(): Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }

    // Vibrates once at full strength. Android scales or mutes a vibration by
    // the setting of its usage (alarm, ring, touch, media...), so the usage
    // decides which phone setting applies. Returns what happened, for the
    // test buttons.
    private fun vibrate(ms: Int, usage: String): String {
        val v = vibrator() ?: return "no vibrator service"
        if (!v.hasVibrator()) return "no vibrator"
        return try {
            val amplitude = if (v.hasAmplitudeControl()) 255 else VibrationEffect.DEFAULT_AMPLITUDE
            val effect = VibrationEffect.createOneShot(ms.toLong(), amplitude)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                val u = when (usage) {
                    "alarm" -> VibrationAttributes.USAGE_ALARM
                    "ring" -> VibrationAttributes.USAGE_RINGTONE
                    "touch" -> VibrationAttributes.USAGE_TOUCH
                    "notification" -> VibrationAttributes.USAGE_NOTIFICATION
                    else -> VibrationAttributes.USAGE_MEDIA
                }
                v.vibrate(effect, VibrationAttributes.createForUsage(u))
            } else {
                val u = when (usage) {
                    "ring" -> AudioAttributes.USAGE_NOTIFICATION_RINGTONE
                    "touch" -> AudioAttributes.USAGE_ASSISTANCE_SONIFICATION
                    "notification" -> AudioAttributes.USAGE_NOTIFICATION
                    "media" -> AudioAttributes.USAGE_MEDIA
                    else -> AudioAttributes.USAGE_ALARM
                }
                @Suppress("DEPRECATION")
                v.vibrate(effect, AudioAttributes.Builder().setUsage(u).build())
            }
            "ok api=${Build.VERSION.SDK_INT} amp=${v.hasAmplitudeControl()} usage=$usage"
        } catch (e: Exception) {
            "error ${e.javaClass.simpleName}: ${e.message}"
        }
    }
}
