package app.stillset.stillset

import io.flutter.embedding.android.FlutterFragmentActivity

// A FragmentActivity, so Health Connect can show its permission screen.
class MainActivity : FlutterFragmentActivity() {
    // Health Connect opens the app to show why it asks for access: start on
    // the privacy policy instead of the home screen.
    override fun getInitialRoute(): String? = when (intent?.action) {
        "androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE",
        "android.intent.action.VIEW_PERMISSION_USAGE" -> "/privacy"
        else -> super.getInitialRoute()
    }
}
