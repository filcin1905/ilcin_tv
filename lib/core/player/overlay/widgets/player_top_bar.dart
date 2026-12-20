// core/player/presentation/controls/player_top_bar.dart

import 'package:flutter/material.dart';
import '../../controls/app_focus_effect.dart';
import '../../controls/player_settings.dart';
import '../../media3/media3_controller.dart';

class PlayerTopBar extends StatelessWidget {
  final String title;
  final VoidCallback onBackPressed;
  final Media3Controller controller;
  final VoidCallback? onInteraction;
  final Color accentColor;

  const PlayerTopBar({
    super.key,
    required this.title,
    required this.onBackPressed,
    required this.controller,
    this.onInteraction,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = (screenWidth * 0.03).clamp(16.0, 40.0);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.8),
            Colors.black.withValues(alpha: 0.0),
          ],
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 10),
      child: SafeArea(
        left: false,
        right: false,
        bottom: false,
        child: Row(
          children: [
            // Geri Tuşu
            AppFocusEffect(
              accentColor: accentColor,
              onTap: onBackPressed,
              borderRadius: BorderRadius.circular(24),
              padding: const EdgeInsets.all(8.0),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),

            // Başlık
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Sağ köşedeki Ayarlar Butonu
            PlayerSettingsButton(
              controller: controller,
              accentColor: accentColor,
              onInteraction: onInteraction,
            ),
          ],
        ),
      ),
    );
  }
}