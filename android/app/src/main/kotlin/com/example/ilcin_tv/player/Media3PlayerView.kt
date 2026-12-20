package com.example.ilcin_tv.player

import android.content.Context
import android.view.View
import androidx.media3.common.util.UnstableApi
import androidx.media3.ui.AspectRatioFrameLayout
import androidx.media3.ui.PlayerView
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

@UnstableApi
class Media3PlayerView(
    context: Context,
    private val playerManager: Media3PlayerManager
) : PlatformView {

    private val playerView: PlayerView = PlayerView(context).apply {
        useController = false
        resizeMode = AspectRatioFrameLayout.RESIZE_MODE_FILL
        player = playerManager.player
    }

    init {
        playerManager.attachPlayerView(playerView)
    }

    override fun getView(): View = playerView

    override fun dispose() {
        playerManager.detachPlayerView(playerView)
        playerView.player = null
    }
}

@UnstableApi
class Media3PlayerViewFactory(
    private val playerManager: Media3PlayerManager
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {

    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        return Media3PlayerView(context, playerManager)
    }
}