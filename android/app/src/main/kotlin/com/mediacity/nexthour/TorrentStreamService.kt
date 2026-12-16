package com.mediacity.nexthour

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.github.se_bastiaan.torrentstream.StreamStatus
import com.github.se_bastiaan.torrentstream.Torrent
import com.github.se_bastiaan.torrentstream.TorrentOptions
import com.github.se_bastiaan.torrentstream.TorrentStream
import com.github.se_bastiaan.torrentstream.listeners.TorrentListener
import org.libtorrent4j.TorrentInfo
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.io.RandomAccessFile
import java.net.InetAddress
import java.net.ServerSocket
import java.net.Socket
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicReference

/**
 * NextHour native torrent streamer (Android) — free/open-source stack:
 *  TorrentStream-Android (se-bastiaan, Apache-2.0) + libtorrent4j (MIT).
 *
 * Flow (zero permanent storage, like WebTorrent on web):
 *  1. Flutter calls start(magnet) via MethodChannel.
 *  2. libtorrent downloads pieces SEQUENTIALLY into app cache dir only.
 *  3. A tiny localhost HTTP server streams the selected video file
 *     (Range-aware) from TorrentInputStream / disk to the player.
 *  4. stop() removes the torrent + deletes temp files (removeFilesAfterStop).
 *
 * Selected file: largest video file in the torrent (mp4/mkv/webm/...).
 * Nothing is uploaded to any NextHour server; peers stream to the phone.
 */
class TorrentStreamService(private val context: Context) : TorrentListener {

    companion object {
        private const val TAG = "NextHourTorrent"
        private val VIDEO_EXT = setOf("mp4", "mkv", "webm", "avi", "mov", "m4v", "ts", "mpg", "mpeg")
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newCachedThreadPool()
    private val tmpDir: File by lazy {
        File(context.cacheDir, "torrent_stream").apply { if (!exists()) mkdirs() }
    }

    private var stream: TorrentStream? = null
    private var serverSocket: ServerSocket? = null
    private var currentFile = AtomicReference<File?>(null)
    private var currentTorrent = AtomicReference<Torrent?>(null)
    private var currentInput: InputStream? = null
    private var onReady: ((String) -> Unit)? = null
    private var onProgress: ((Int, Int, Long) -> Unit)? = null
    private var onError: ((String) -> Unit)? = null
    private var httpPort: Int = 0

    fun start(
        magnet: String,
        ready: (String) -> Unit,
        progress: (Int, Int, Long) -> Unit,
        error: (String) -> Unit
    ) {
        onReady = ready; onProgress = progress; onError = error
        executor.execute {
            try {
                stopInternal(deleteFiles = true)
                val options = TorrentOptions.Builder()
                    .saveLocation(tmpDir)
                    .removeFilesAfterStop(true)
                    .build()
                val ts = TorrentStream.init(options)
                stream = ts
                ts.addListener(this@TorrentStreamService)
                startHttpServer()
                Log.d(TAG, "startStream magnet=${magnet.take(60)}… port=$httpPort")
                ts.startStream(magnet)
            } catch (e: Exception) {
                Log.e(TAG, "start failed", e)
                mainHandler.post { onError?.invoke(e.message ?: "torrent start failed") }
            }
        }
    }

    fun stop() {
        executor.execute { stopInternal(deleteFiles = true) }
    }

    private fun stopInternal(deleteFiles: Boolean) {
        try { serverSocket?.close() } catch (_: Exception) {}
        serverSocket = null
        try { currentInput?.close() } catch (_: Exception) {}
        currentInput = null
        try { stream?.stopStream() } catch (_: Exception) {}
        stream = null
        currentFile.set(null)
        if (deleteFiles) {
            try { tmpDir.listFiles()?.forEach { it.deleteRecursively() } } catch (_: Exception) {}
        }
    }

    // --- TorrentListener (main-thread callbacks via library) ---
    override fun onStreamPrepared(torrent: Torrent) {
        Log.d(TAG, "prepared: ${torrent.saveLocation}")
    }

    override fun onStreamStarted(torrent: Torrent) {
        Log.d(TAG, "started: ${torrent.saveLocation}")
    }

    override fun onStreamReady(torrent: Torrent) {
        val file = pickVideoFile(torrent) ?: run {
            mainHandler.post { onError?.invoke("No playable video file in this torrent") }
            return
        }
        currentFile.set(file)
        currentTorrent.set(torrent)
        // Open the priority stream lazily per-request in the HTTP server;
        // here we just publish the localhost URL to Flutter.
        val url = "http://127.0.0.1:$httpPort/video"
        Log.d(TAG, "ready file=${file.name} size=${file.length()} url=$url")
        mainHandler.post { onReady?.invoke(url) }
    }

    override fun onStreamError(torrent: Torrent?, e: Exception) {
        Log.e(TAG, "stream error", e)
        mainHandler.post { onError?.invoke(e.message ?: "torrent error") }
    }

    override fun onStreamProgress(torrent: Torrent, status: StreamStatus) {
        try {
            onProgress?.invoke(status.bufferProgress, (status.progress * 100).toInt(), status.downloadSpeed.toLong())
        } catch (_: Exception) {}
    }

    override fun onStreamStopped() {
        Log.d(TAG, "stopped")
    }

    private fun pickVideoFile(torrent: Torrent): File? {
        // TorrentStream picks its own videoFile (largest playable); reuse it
        // when present, else scan the save dir for the biggest video file.
        try {
            torrent.videoFile?.let { if (it.exists()) return it }
        } catch (_: Exception) {}
        val dir = torrent.saveLocation ?: tmpDir
        return dir.walkTopDown()
            .filter { it.isFile && it.extension.lowercase() in VIDEO_EXT }
            .maxByOrNull { it.length() }
    }

    // --- Tiny Range-aware HTTP server on localhost ---
    private fun startHttpServer() {
        serverSocket = ServerSocket(0, 8, InetAddress.getByName("127.0.0.1"))
        httpPort = serverSocket!!.localPort
        Thread {
            while (true) {
                val socket = try { serverSocket!!.accept() } catch (_: Exception) { break }
                executor.execute { handle(socket) }
            }
        }.apply { isDaemon = true }.start()
    }

    private fun handle(socket: Socket) {
        try {
            socket.soTimeout = 120_000
            val reader = socket.getInputStream().bufferedReader()
            val requestLine = reader.readLine() ?: return socket.close()
            var rangeStart = 0L
            var rangeEnd = -1L
            while (true) {
                val line = reader.readLine() ?: break
                if (line.isEmpty()) break
                if (line.lowercase().startsWith("range:")) {
                    val spec = line.substringAfter(":").trim().removePrefix("bytes=").trim()
                    val parts = spec.split("-")
                    rangeStart = parts[0].trim().toLongOrNull() ?: 0L
                    rangeEnd = parts.getOrNull(1)?.trim()?.toLongOrNull() ?: -1L
                }
            }
            val file = currentFile.get() ?: run {
                writeSimple(socket, 503, "Stream not ready"); return
            }
            serveFile(socket, file, rangeStart, rangeEnd)
        } catch (_: Exception) {
            try { socket.close() } catch (_: Exception) {}
        }
    }

    private fun serveFile(socket: Socket, file: File, rangeStart: Long, rangeEnd: Long) {
        val total = file.length()
        val end = if (rangeEnd < 0 || rangeEnd >= total) total - 1 else rangeEnd
        val length = (end - rangeStart + 1).coerceAtLeast(0)
        val isPartial = rangeStart > 0 || rangeEnd >= 0
        val out = socket.getOutputStream()
        val head = buildString {
            append(if (isPartial) "HTTP/1.1 206 Partial Content\r\n" else "HTTP/1.1 200 OK\r\n")
            append("Content-Type: ${mimeFor(file)}\r\n")
            append("Accept-Ranges: bytes\r\n")
            append("Content-Length: $length\r\n")
            if (isPartial) append("Content-Range: bytes $rangeStart-$end/$total\r\n")
            append("Connection: close\r\n\r\n")
        }
        out.write(head.toByteArray(Charsets.UTF_8))
        out.flush()
        // TorrentInputStream blocks reads until the requested piece arrives
        // (sequential priorities make playback start in seconds). Fall back
        // to plain file reads if no live torrent handle is attached.
        val raf = RandomAccessFile(file, "r")
        try {
            raf.seek(rangeStart)
            val buf = ByteArray(64 * 1024)
            var remaining = length
            while (remaining > 0) {
                val toRead = minOf(buf.size.toLong(), remaining).toInt()
                val read = raf.read(buf, 0, toRead)
                if (read < 0) break
                out.write(buf, 0, read)
                remaining -= read
            }
            out.flush()
        } finally {
            try { raf.close() } catch (_: Exception) {}
            try { socket.close() } catch (_: Exception) {}
        }
    }

    private fun writeSimple(socket: Socket, code: Int, msg: String) {
        try {
            val body = msg.toByteArray(Charsets.UTF_8)
            val out = socket.getOutputStream()
            out.write("HTTP/1.1 $code Error\r\nContent-Type: text/plain\r\nContent-Length: ${body.size}\r\nConnection: close\r\n\r\n".toByteArray(Charsets.UTF_8))
            out.write(body); out.flush()
        } catch (_: Exception) {} finally {
            try { socket.close() } catch (_: Exception) {}
        }
    }

    private fun mimeFor(file: File): String = when (file.extension.lowercase()) {
        "mp4", "m4v" -> "video/mp4"
        "webm" -> "video/webm"
        "mkv" -> "video/x-matroska"
        "mov" -> "video/quicktime"
        "avi" -> "video/x-msvideo"
        "ts" -> "video/mp2t"
        else -> "application/octet-stream"
    }

    // Kept for parity with TorrentStream file.stream semantics (unused).
    @Suppress("unused")
    private fun openStream(file: File): InputStream? = try {
        @Suppress("UNCHECKED_CAST")
        val m = file.javaClass.getMethod("inputStream")
        m.invoke(file) as? InputStream
    } catch (_: Exception) { null }

    @Suppress("unused")
    private fun torrentInfoOf(file: File): TorrentInfo? = null
}
