// lib/core/player/controls/video_ratio.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../media3/media3_controller.dart';
import '../media3/media3_video_view.dart';

enum VideoRatio {
  fill,    // Doldur (varsayılan - ekranı kaplar, fazla kısımlar kırpılır)
  fit,     // Sığdır (orijinal en-boy oranı korunur, taşma/kırpma olmaz)
  stretch, // Uzat (ekranı tam doldurur, oran esner)
}

extension VideoRatioExtension on VideoRatio {
  String get label {
    switch (this) {
      case VideoRatio.fill:
        return 'Doldur';
      case VideoRatio.fit:
        return 'Sığdır';
      case VideoRatio.stretch:
        return 'Uzat';
    }
  }

  VideoRatio get next {
    switch (this) {
      case VideoRatio.fill:
        return VideoRatio.stretch;
      case VideoRatio.stretch:
        return VideoRatio.fit;
      case VideoRatio.fit:
        return VideoRatio.fill;
    }
  }

  BoxFit get boxFit {
    switch (this) {
      case VideoRatio.fill:
        return BoxFit.cover;
      case VideoRatio.fit:
        return BoxFit.contain;
      case VideoRatio.stretch:
        return BoxFit.fill;
    }
  }

  Widget buildPlayerView({
    required Media3Controller controller,
    required Color accentColor,
    bool showBufferingIndicator = true,
  }) {
    return Media3VideoView(
      controller: controller,
      accentColor: accentColor,
      showBufferingIndicator: showBufferingIndicator,
    );
  }
}

class VideoRatioButton extends StatefulWidget {
  const VideoRatioButton({
    super.key,
    this.currentRatio = VideoRatio.fill,
    required this.onRatioChanged,
    required this.accentColor,
    this.onInteraction,
  });

  final VideoRatio currentRatio;
  final ValueChanged<VideoRatio> onRatioChanged;
  final Color accentColor;
  final VoidCallback? onInteraction;

  @override
  State<VideoRatioButton> createState() => _VideoRatioButtonState();
}

class _VideoRatioButtonState extends State<VideoRatioButton> {
  bool _focused = false;

  void _handleTrigger() {
    widget.onRatioChanged(widget.currentRatio.next);
    widget.onInteraction?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = _focused;

    return Focus(
      onFocusChange: (focused) {
        if (_focused != focused) {
          setState(() => _focused = focused);
        }
      },
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.select ||
                event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
          _handleTrigger();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: InkWell(
        onTap: _handleTrigger,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isFocused
                ? widget.accentColor.withValues(alpha: 0.25)
                : Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isFocused ? widget.accentColor : Colors.white24,
              width: isFocused ? 1.5 : 1,
            ),
          ),
          child: const Icon(
            Icons.aspect_ratio_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
    );
  }
}