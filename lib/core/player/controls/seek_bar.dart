// core/player/presentation/controls/seek_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../media3/media3_controller.dart';

class PlayerSeekbar extends StatefulWidget {
  final Media3Controller controller;
  final Color accentColor;
  final VoidCallback? onInteraction;

  const PlayerSeekbar({
    super.key,
    required this.controller,
    required this.accentColor,
    this.onInteraction,
  });

  @override
  State<PlayerSeekbar> createState() => _PlayerSeekbarState();
}

class _PlayerSeekbarState extends State<PlayerSeekbar> {
  late final FocusNode _seekFocusNode;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _seekFocusNode = FocusNode(debugLabel: 'SeekbarFocusNode');
    _seekFocusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted && _seekFocusNode.hasFocus != _hasFocus) {
      setState(() {
        _hasFocus = _seekFocusNode.hasFocus;
      });
    }
  }

  @override
  void dispose() {
    _seekFocusNode.removeListener(_handleFocusChange);
    _seekFocusNode.dispose();
    super.dispose();
  }

  String _formatDuration(Duration position) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(position.inHours);
    final minutes = twoDigits(position.inMinutes.remainder(60));
    final seconds = twoDigits(position.inSeconds.remainder(60));

    return position.inHours > 0
        ? '$hours:$minutes:$seconds'
        : '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) {
        final position = widget.controller.position;
        final duration = widget.controller.duration;

        final maxSeconds = duration.inSeconds.toDouble();
        final currentSeconds = position.inSeconds.clamp(0, duration.inSeconds).toDouble();

        return Focus(
          focusNode: _seekFocusNode,
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent) {
              final currentPos = widget.controller.position;
              final totalDuration = widget.controller.duration;

              if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                final target = currentPos - const Duration(seconds: 10);
                widget.controller.seekTo(target < Duration.zero ? Duration.zero : target);
                widget.onInteraction?.call();
                return KeyEventResult.handled;
              } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                final target = currentPos + const Duration(seconds: 10);
                widget.controller.seekTo(target > totalDuration ? totalDuration : target);
                widget.onInteraction?.call();
                return KeyEventResult.handled;
              }
            }
            return KeyEventResult.ignored;
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              boxShadow: _hasFocus
                  ? [
                      BoxShadow(
                        color: widget.accentColor.withValues(alpha: 0.20),
                        blurRadius: 8,
                        spreadRadius: 0,
                      ),
                    ]
                  : const [],
            ),
            child: Row(
              children: [
                // 1. Geçen Süre
                Text(
                  _formatDuration(position),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 12),

                // 2. İlerleme Çubuğu
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: widget.accentColor,
                      inactiveTrackColor: _hasFocus ? Colors.white38 : Colors.white24,
                      thumbColor: widget.accentColor,
                      trackHeight: _hasFocus ? 5.0 : 4.0,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
                      overlayColor: Colors.transparent,
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 0.0),
                    ),
                    child: Slider(
                      value: maxSeconds > 0 ? currentSeconds.clamp(0, maxSeconds) : 0.0,
                      min: 0.0,
                      max: maxSeconds > 0 ? maxSeconds : 1.0,
                      onChanged: (value) {
                        widget.onInteraction?.call();
                        widget.controller.seekTo(Duration(seconds: value.toInt()));
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // 3. Toplam Süre
                Text(
                  _formatDuration(duration),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}