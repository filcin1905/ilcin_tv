// core/player/presentation/controls/player_volume_slider.dart

import 'package:flutter/material.dart';

class PlayerVolumeSlider extends StatelessWidget {
  final double volume; // 0.0 ile 100.0 arası (media_kit için)
  final ValueChanged<double> onChanged;
  final Color accentColor;
  final VoidCallback? onInteraction;

  const PlayerVolumeSlider({
    super.key,
    required this.volume,
    required this.onChanged,
    required this.accentColor,
    this.onInteraction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 200,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF151922).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(
            Icons.volume_up_rounded,
            color: Colors.white70,
            size: 20,
          ),
          Expanded(
            child: RotatedBox(
              quarterTurns: -1, // Yatay slider'ı dikey hale getirir
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: accentColor,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: Colors.white,
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                ),
                child: Slider(
                  value: volume.clamp(0.0, 100.0),
                  min: 0.0,
                  max: 100.0,
                  onChanged: (val) {
                    onInteraction?.call();
                    onChanged(val);
                  },
                ),
              ),
            ),
          ),
          Text(
            '${volume.toInt()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}