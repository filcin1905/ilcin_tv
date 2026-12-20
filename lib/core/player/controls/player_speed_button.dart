// core/player/presentation/controls/player_speed_button.dart

import 'package:flutter/material.dart';
import 'app_focus_effect.dart';

class PlayerSpeedButton extends StatelessWidget {
  final double currentSpeed;
  final ValueChanged<double> onSpeedChanged;
  final Color accentColor;

  const PlayerSpeedButton({
    super.key,
    required this.currentSpeed,
    required this.onSpeedChanged,
    required this.accentColor,
  });

  // Döngüye girecek hız seçenekleri
  static const List<double> _speeds = [1.0, 1.25, 1.5, 2.0, 0.5, 0.75];

  void _handlePress() {
    final currentIndex = _speeds.indexOf(currentSpeed);
    final nextIndex = (currentIndex != -1 ? currentIndex + 1 : 0) % _speeds.length;
    onSpeedChanged(_speeds[nextIndex]);
  }

  @override
  Widget build(BuildContext context) {
    return AppFocusEffect(
      accentColor: accentColor,
      onTap: _handlePress,
      borderRadius: BorderRadius.circular(8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.speed_rounded,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 8),
          Text(
            '${currentSpeed}x',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}