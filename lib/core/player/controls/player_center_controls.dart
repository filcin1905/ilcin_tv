// core/player/presentation/controls/player_center_controls.dart

import 'package:flutter/material.dart';
import 'app_focus_effect.dart';

class PlayerCenterControls extends StatelessWidget {
  final VoidCallback onPlayPause;
  final VoidCallback onRewind;
  final VoidCallback onForward;
  final bool isPlaying;
  final Color accentColor;

  const PlayerCenterControls({
    super.key,
    required this.onPlayPause,
    required this.onRewind,
    required this.onForward,
    required this.isPlaying,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FocusTraversalGroup(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. Geri Sarma Butonu (-10sn)
            AppFocusEffect(
              accentColor: accentColor,
              onTap: onRewind,
              borderRadius: BorderRadius.circular(32),
              padding: const EdgeInsets.all(12.0),
              child: const Icon(
                Icons.replay_10,
                color: Colors.white,
                size: 36,
              ),
            ),
            const SizedBox(width: 30),

            // 2. Play / Pause Butonu
            AppFocusEffect(
              accentColor: accentColor,
              onTap: onPlayPause,
              borderRadius: BorderRadius.circular(40),
              padding: const EdgeInsets.all(12.0),
              child: Icon(
                isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                color: Colors.white,
                size: 56,
              ),
            ),
            const SizedBox(width: 30),

            // 3. İleri Sarma Butonu (+10sn)
            AppFocusEffect(
              accentColor: accentColor,
              onTap: onForward,
              borderRadius: BorderRadius.circular(32),
              padding: const EdgeInsets.all(12.0),
              child: const Icon(
                Icons.forward_10,
                color: Colors.white,
                size: 36,
              ),
            ),
          ],
        ),
      ),
    );
  }
}