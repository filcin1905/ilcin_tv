package com.example.ilcin_tv.player

import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.TrackSelectionOverride
import androidx.media3.common.Tracks
import androidx.media3.common.VideoSize
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory
import androidx.media3.exoplayer.trackselection.DefaultTrackSelector
import androidx.media3.ui.AspectRatioFrameLayout
import androidx.media3.ui.PlayerView
import io.flutter.plugin.common.EventChannel

@UnstableApi
class Media3PlayerManager(private val context: Context) {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var eventSink: EventChannel.EventSink? = null
    private var progressRunnable: Runnable? = null

    private val httpDataSourceFactory = DefaultHttpDataSource.Factory()
        .setAllowCrossProtocolRedirects(true)
        .setConnectTimeoutMs(15_000)
        .setReadTimeoutMs(15_000)

    private val trackSelector = DefaultTrackSelector(context)

    val player: ExoPlayer = ExoPlayer.Builder(context)
        .setTrackSelector(trackSelector)
        .setMediaSourceFactory(DefaultMediaSourceFactory(httpDataSourceFactory))
        .build()

    private val attachedPlayerViews = mutableSetOf<PlayerView>()
    private var currentResizeModeConstant: Int = AspectRatioFrameLayout.RESIZE_MODE_FILL

    private val audioGroupMap = mutableMapOf<String, Tracks.Group>()
    private val textGroupMap = mutableMapOf<String, Tracks.Group>()

    init {
        player.addListener(object : Player.Listener {
            override fun onPlaybackStateChanged(playbackState: Int) {
                emitState()
            }

            override fun onIsPlayingChanged(isPlaying: Boolean) {
                emitState()
            }

            override fun onTracksChanged(tracks: Tracks) {
                rebuildTrackMaps(tracks)
                emitState()
            }

            override fun onVideoSizeChanged(videoSize: VideoSize) {
                emitState()
            }

            override fun onPlayerError(error: PlaybackException) {
                emitError(error.localizedMessage ?: "Oynatıcı hatası")
            }
        })

        startProgressLoop()
    }

    fun attachPlayerView(view: PlayerView) {
        attachedPlayerViews.add(view)
        view.resizeMode = currentResizeModeConstant
    }

    fun detachPlayerView(view: PlayerView) {
        attachedPlayerViews.remove(view)
    }

    fun setResizeMode(mode: String) {
        val mapped = when (mode.lowercase()) {
            "fit", "contain" -> AspectRatioFrameLayout.RESIZE_MODE_FIT
            "stretch", "fill" -> AspectRatioFrameLayout.RESIZE_MODE_FILL
            "zoom", "cover", "default" -> AspectRatioFrameLayout.RESIZE_MODE_ZOOM
            else -> AspectRatioFrameLayout.RESIZE_MODE_FILL
        }
        currentResizeModeConstant = mapped
        mainHandler.post {
            for (view in attachedPlayerViews) {
                view.resizeMode = mapped
            }
        }
    }

    fun setEventSink(sink: EventChannel.EventSink?) {
        eventSink = sink
        emitState()
    }

    fun openMedia(url: String, headers: Map<String, String> = emptyMap()) {
        if (url.isBlank()) {
            emitError("Geçersiz yayın adresi")
            return
        }

        val requestHeaders = mutableMapOf<String, String>()
        if (headers.keys.none { it.equals("User-Agent", ignoreCase = true) }) {
            requestHeaders["User-Agent"] = "IPTVSmartersPro"
        }
        for ((key, value) in headers) {
            if (key.isNotBlank() && value.isNotBlank()) {
                requestHeaders[key] = value
            }
        }
        httpDataSourceFactory.setDefaultRequestProperties(requestHeaders)

        audioGroupMap.clear()
        textGroupMap.clear()

        val mediaItem = MediaItem.fromUri(url)
        player.stop()
        player.clearMediaItems()
        player.setMediaItem(mediaItem)
        player.prepare()
        player.playWhenReady = true
        emitState()
    }

    fun play() {
        player.playWhenReady = true
        player.play()
    }

    fun pause() {
        player.playWhenReady = false
        player.pause()
    }

    fun seekTo(positionMs: Long) {
        player.seekTo(positionMs.coerceAtLeast(0L))
    }

    fun setVolume(volume0to1: Float) {
        player.volume = volume0to1.coerceIn(0f, 1f)
    }

    fun setPlaybackSpeed(speed: Float) {
        player.setPlaybackSpeed(speed.coerceIn(0.25f, 2.0f))
    }

    fun getTracks(): Map<String, Any> {
        rebuildTrackMaps(player.currentTracks)

        val audioList = ArrayList<Any>()
        audioGroupMap.forEach { (groupKey, group) ->
            for (i in 0 until group.length) {
                val format = group.getTrackFormat(i)
                val label = format.label
                    ?: format.language?.uppercase()
                    ?: "Ses ${audioList.size + 1}"
                val entry = LinkedHashMap<String, Any>()
                entry["id"] = "$groupKey#$i"
                entry["groupKey"] = groupKey
                entry["trackIndex"] = i
                entry["label"] = label
                entry["language"] = format.language ?: ""
                entry["isSelected"] = group.isTrackSelected(i)
                audioList.add(entry)
            }
        }

        val subtitleList = ArrayList<Any>()
        textGroupMap.forEach { (groupKey, group) ->
            for (i in 0 until group.length) {
                val format = group.getTrackFormat(i)
                val label = format.label
                    ?: format.language?.uppercase()
                    ?: "Altyazı ${subtitleList.size + 1}"
                val entry = LinkedHashMap<String, Any>()
                entry["id"] = "$groupKey#$i"
                entry["groupKey"] = groupKey
                entry["trackIndex"] = i
                entry["label"] = label
                entry["language"] = format.language ?: ""
                entry["isSelected"] = group.isTrackSelected(i)
                subtitleList.add(entry)
            }
        }

        val result = LinkedHashMap<String, Any>()
        result["audio"] = audioList
        result["subtitles"] = subtitleList
        return result
    }

    fun selectAudioTrack(groupKey: String, trackIndex: Int) {
        val group = audioGroupMap[groupKey] ?: return
        if (trackIndex !in 0 until group.length) return

        val params = player.trackSelectionParameters
            .buildUpon()
            .setTrackTypeDisabled(C.TRACK_TYPE_AUDIO, false)
            .setOverrideForType(
                TrackSelectionOverride(group.mediaTrackGroup, listOf(trackIndex))
            )
            .build()
        player.trackSelectionParameters = params
        emitState()
    }

    fun selectSubtitleTrack(groupKey: String?, trackIndex: Int?) {
        if (groupKey == null || trackIndex == null) {
            val params = player.trackSelectionParameters
                .buildUpon()
                .setTrackTypeDisabled(C.TRACK_TYPE_TEXT, true)
                .clearOverridesOfType(C.TRACK_TYPE_TEXT)
                .build()
            player.trackSelectionParameters = params
            emitState()
            return
        }

        val group = textGroupMap[groupKey] ?: return
        if (trackIndex !in 0 until group.length) return

        val params = player.trackSelectionParameters
            .buildUpon()
            .setTrackTypeDisabled(C.TRACK_TYPE_TEXT, false)
            .setOverrideForType(
                TrackSelectionOverride(group.mediaTrackGroup, listOf(trackIndex))
            )
            .build()
        player.trackSelectionParameters = params
        emitState()
    }

    private fun rebuildTrackMaps(tracks: Tracks) {
        audioGroupMap.clear()
        textGroupMap.clear()

        var audioIdx = 0
        var textIdx = 0

        for (group in tracks.groups) {
            when (group.type) {
                C.TRACK_TYPE_AUDIO -> {
                    audioGroupMap["audio_${audioIdx++}"] = group
                }
                C.TRACK_TYPE_TEXT -> {
                    textGroupMap["text_${textIdx++}"] = group
                }
            }
        }
    }

    private fun startProgressLoop() {
        progressRunnable = object : Runnable {
            override fun run() {
                if (player.isPlaying) {
                    emitState()
                }
                mainHandler.postDelayed(this, 500L)
            }
        }
        mainHandler.post(progressRunnable!!)
    }

    private fun emitState() {
        val sink = eventSink ?: return
        val size = player.videoSize
        val stateMap = mapOf(
            "type" to "state",
            "isInitialized" to (player.playbackState != Player.STATE_IDLE),
            "isPlaying" to player.isPlaying,
            "isBuffering" to (player.playbackState == Player.STATE_BUFFERING),
            "positionMs" to player.currentPosition.coerceAtLeast(0L),
            "durationMs" to if (player.duration == C.TIME_UNSET) 0L else player.duration.coerceAtLeast(0L),
            "width" to size.width,
            "height" to size.height,
        )
        mainHandler.post { sink.success(stateMap) }
    }

    private fun emitError(message: String) {
        val sink = eventSink ?: return
        mainHandler.post {
            sink.success(
                mapOf(
                    "type" to "error",
                    "message" to message,
                )
            )
        }
    }

    fun dispose() {
        progressRunnable?.let { mainHandler.removeCallbacks(it) }
        progressRunnable = null
        attachedPlayerViews.clear()
        player.release()
    }
}