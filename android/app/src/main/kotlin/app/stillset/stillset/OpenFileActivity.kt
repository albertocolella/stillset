package app.stillset.stillset

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

// Takes a file from another app and opens Stillset on it. Separate from
// MainActivity, which would start a second time inside the other app.
class OpenFileActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val uri = sent()
        // Only what another app hands over, never a path.
        if (uri?.scheme != "content" || savedInstanceState != null) {
            finish()
            return
        }
        thread {
            val copied = copy(uri)
            runOnUiThread {
                if (copied) {
                    startActivity(Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                }
                finish()
            }
        }
    }

    private fun sent(): Uri? = when {
        intent?.action != Intent.ACTION_SEND -> intent?.data
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU ->
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        else -> {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri
        }
    }

    // Read by lib/data/incoming_file.dart. Renamed at the end, so that a half
    // copied file is never read.
    private fun copy(uri: Uri): Boolean = try {
        val part = File(cacheDir, "incoming.part")
        contentResolver.openInputStream(uri)?.use { from ->
            part.outputStream().use { to ->
                val buffer = ByteArray(64 * 1024)
                var total = 0L
                while (true) {
                    val n = from.read(buffer)
                    if (n < 0) break
                    total += n
                    if (total > MAX_BYTES) throw IOException("Too large")
                    to.write(buffer, 0, n)
                }
            }
            part.renameTo(File(cacheDir, "incoming"))
        } ?: false
    } catch (e: Exception) {
        false
    }

    private companion object {
        const val MAX_BYTES = 200L * 1024 * 1024
    }
}
