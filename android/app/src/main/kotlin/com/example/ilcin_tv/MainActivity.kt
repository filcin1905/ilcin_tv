package com.example.ilcin_tv

import androidx.media3.common.util.UnstableApi
import com.example.ilcin_tv.player.Media3PlayerManager
import com.example.ilcin_tv.player.Media3PlayerViewFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

@UnstableApi
class MainActivity : FlutterActivity() {
    private val methodChannelName = "ilcin_tv/media3_methods"
    private val eventChannelName = "ilcin_tv/media3_events"
    private val viewTypeId = "ilcin_tv/media3_player_view"

    private var playerManager: Media3PlayerManager? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val manager = Media3PlayerManager(applicationContext)
        playerManager = manager

        flutterEngine.platformViewsController.registry.registerViewFactory(
            viewTypeId,
            Media3PlayerViewFactory(manager)
        )

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openMedia", "open" -> {
                        val url = call.argument<String>("url") ?: ""
                        val rawHeaders = call.argument<Any>("headers") as? Map<*, *>
                        val headers: Map<String, String> = rawHeaders
                            ?.mapNotNull { (k, v) ->
                                val key = k?.toString()
                                val value = v?.toString()
                                if (!key.isNullOrBlank() && value != null) key to value else null
                            }
                            ?.toMap()
                            ?: emptyMap()
                        manager.openMedia(url, headers)
                        result.success(null)
                    }
                    "play" -> {
                        manager.play()
                        result.success(null)
                    }
                    "pause" -> {
                        manager.pause()
                        result.success(null)
                    }
                    "seekTo" -> {
                        val positionMs = (call.argument<Number>("positionMs")?.toLong()) ?: 0L
                        manager.seekTo(positionMs)
                        result.success(null)
                    }
                    "setVolume" -> {
                        val volume = (call.argument<Number>("volume")?.toFloat()) ?: 1.0f
                        manager.setVolume(volume)
                        result.success(null)
                    }
                    "setPlaybackSpeed" -> {
                        val speed = (call.argument<Number>("speed")?.toFloat()) ?: 1.0f
                        manager.setPlaybackSpeed(speed)
                        result.success(null)
                    }
                    "setResizeMode" -> {
                        val mode = call.argument<String>("mode") ?: "fill"
                        manager.setResizeMode(mode)
                        result.success(null)
                    }
                    "getTracks" -> {
                        result.success(manager.getTracks())
                    }
                    "selectAudioTrack" -> {
                        val groupKey = call.argument<String>("groupKey") ?: ""
                        val trackIndex = call.argument<Int>("trackIndex") ?: -1
                        manager.selectAudioTrack(groupKey, trackIndex)
                        result.success(null)
                    }
                    "selectSubtitleTrack" -> {
                        val groupKey = call.argument<String>("groupKey")
                        val trackIndex = call.argument<Int>("trackIndex")
                        manager.selectSubtitleTrack(groupKey, trackIndex)
                        result.success(null)
                    }
                    "dispose" -> {
                        manager.dispose()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    manager.setEventSink(events)
                }

                override fun onCancel(arguments: Any?) {
                    manager.setEventSink(null)
                }
            })
    }

    override fun onDestroy() {
        playerManager?.dispose()
        playerManager = null
        super.onDestroy()
    }
}