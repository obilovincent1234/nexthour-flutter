package com.mediacity.nexthour

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Flutter bridge for NextHour native torrent streaming.
 * Channel: com.mediacity.nexthour/torrent
 *  start(magnet) -> {url} once ready; events: onProgress/onError via invokeMethod.
 *  stop()
 */
class TorrentPlugin(private val context: Context) : MethodChannel.MethodCallHandler {

    private var channel: MethodChannel? = null
    private var service: TorrentStreamService? = null

    fun register(flutterEngine: FlutterEngine) {
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        channel?.setMethodCallHandler(this)
        service = TorrentStreamService(context.applicationContext)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> {
                val magnet = call.argument<String>("magnet")?.trim().orEmpty()
                if (!magnet.startsWith("magnet:")) {
                    result.error("BAD_MAGNET", "Expected a magnet: link", null)
                    return
                }
                val svc = service ?: TorrentStreamService(context.applicationContext).also { service = it }
                svc.start(
                    magnet = magnet,
                    ready = { url ->
                        val payload = mapOf("url" to url)
                        channel?.invokeMethod("onReady", payload)
                        result.success(payload)
                    },
                    progress = { buffer, overall, speed ->
                        channel?.invokeMethod(
                            "onProgress",
                            mapOf("buffer" to buffer, "overall" to overall, "speed" to speed)
                        )
                    },
                    error = { msg ->
                        channel?.invokeMethod("onError", mapOf("error" to msg))
                        // Only complete the pending start() once via success map;
                        // guard against double-reply by catching in caller if needed.
                        try {
                            result.success(mapOf("url" to null, "error" to msg))
                        } catch (_: Exception) {
                        }
                    }
                )
            }
            "stop" -> {
                service?.stop()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    companion object {
        const val CHANNEL = "com.mediacity.nexthour/torrent"
    }
}
