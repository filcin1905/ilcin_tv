// lib/core/player/media3/media3_video_view.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilcin_tv/core/player/media3/media3_controller.dart';

class Media3VideoView extends StatefulWidget {
  const Media3VideoView({
    super.key,
    required this.controller,
    required this.accentColor,
    this.showBufferingIndicator = true,
  });

  final Media3Controller controller;
  final Color accentColor;
  final bool showBufferingIndicator;

  @override
  State<Media3VideoView> createState() => _Media3VideoViewState();
}

class _Media3VideoViewState extends State<Media3VideoView> {
  static const String _viewType = 'ilcin_tv/media3_player_view';

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(
          child: Text(
            'Media3 oynatıcı yalnızca Android cihazlarda desteklenir.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ),
      );
    }

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const AndroidView(
            viewType: _viewType,
            creationParamsCodec: StandardMessageCodec(),
          ),
          ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              if (widget.controller.errorMessage != null) {
                return ColoredBox(
                  color: Colors.black87,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        widget.controller.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                    ),
                  ),
                );
              }

              if (widget.showBufferingIndicator && widget.controller.isBuffering) {
                return Center(
                  child: CircularProgressIndicator(color: widget.accentColor),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}