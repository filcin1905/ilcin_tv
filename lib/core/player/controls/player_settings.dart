// core/player/presentation/controls/player_settings_button.dart

import 'package:flutter/material.dart';
import '../media3/media3_controller.dart';
import '../presentation/player_settings_dialog.dart';
import 'app_focus_effect.dart';

class PlayerSettingsButton extends StatelessWidget {
  final Media3Controller controller;
  final Color accentColor;
  final VoidCallback? onInteraction;

  const PlayerSettingsButton({
    super.key,
    required this.controller,
    required this.accentColor,
    this.onInteraction,
  });

  void _showPlayerSettingsModal(BuildContext context) {
    onInteraction?.call();
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'PlayerSettingsModal',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: anim1,
            curve: Curves.easeOutCubic,
          ),
          child: FadeTransition(
            opacity: anim1,
            child: Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: PlayerSettingsDialog(
                controller: controller,
                accentColor: accentColor,
                onInteraction: onInteraction,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppFocusEffect(
      accentColor: accentColor,
      onTap: () => _showPlayerSettingsModal(context),
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(8.0),
      child: const Icon(
        Icons.settings,
        color: Colors.white,
        size: 24,
      ),
    );
  }
}