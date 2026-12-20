// core/player/overlay/widgets/player_center.dart

import 'package:flutter/material.dart';
import '../../../utils/device_service.dart';
import '../../controls/brightness_slider.dart';
import '../../controls/volume_slider.dart';
import '../../controls/player_center_controls.dart';

class PlayerCenter extends StatelessWidget {
  final bool isLive;
  final bool isPlaying;
  final bool isBuffering;
  final Color accentColor;
  final double brightness;
  final double volume;
  final ValueChanged<double> onBrightnessChanged;
  final ValueChanged<double> onVolumeChanged;
  final VoidCallback onPlayPauseToggle;
  final VoidCallback onRewind;
  final VoidCallback onForward;
  final VoidCallback? onInteraction;

  const PlayerCenter({
    super.key,
    required this.isLive,
    required this.isPlaying,
    required this.isBuffering,
    required this.accentColor,
    required this.brightness,
    required this.volume,
    required this.onBrightnessChanged,
    required this.onVolumeChanged,
    required this.onPlayPauseToggle,
    required this.onRewind,
    required this.onForward,
    this.onInteraction,
  });

  Widget _buildCenterContent() {
    if (isBuffering) {
      return SizedBox(
        width: 56,
        height: 56,
        child: CircularProgressIndicator(
          color: accentColor,
          strokeWidth: 4.0,
        ),
      );
    }

    if (isLive) {
      return const SizedBox.shrink();
    }

    return PlayerCenterControls(
      isPlaying: isPlaying,
      accentColor: accentColor,
      onPlayPause: onPlayPauseToggle,
      onRewind: onRewind,
      onForward: onForward,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTv = DeviceService.isTV;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = isTv
        ? (screenWidth * 0.08).clamp(48.0, 120.0)
        : (screenWidth * 0.04).clamp(16.0, 64.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. SOL TARAF: Parlaklık Slider (Sadece Mobil)
          if (!isTv)
            PlayerBrightnessSlider(
              brightness: brightness,
              onChanged: onBrightnessChanged,
              accentColor: accentColor,
              onInteraction: onInteraction,
            )
          else
            const SizedBox(width: 48),

          // 2. ORTA ALAN: Buffer varsa dönen çember, yoksa moduna göre kontrol butonları
          Expanded(
            child: Center(
              child: _buildCenterContent(),
            ),
          ),

          // 3. SAĞ TARAF: Ses Slider (Sadece Mobil)
          if (!isTv)
            PlayerVolumeSlider(
              volume: volume,
              onChanged: onVolumeChanged,
              accentColor: accentColor,
              onInteraction: onInteraction,
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }
}