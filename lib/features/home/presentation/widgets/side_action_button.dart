import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class SideActionButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;
  final bool autofocus;

  const SideActionButton({
    super.key,
    required this.title,
    required this.icon,
    required this.accentColor,
    this.onTap,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppFocusBorder(
      autofocus: autofocus,
      onTap: onTap,
      activeColor: accentColor,
      // Dış kart arka planı ve pasif durum kenarlığı
      backgroundColor: const Color(0xFF151922).withValues(alpha: 0.85),
      borderColor: Colors.white.withValues(alpha: 0.08),
      borderRadius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      builder: (context, isFocused) {
        return Row(
          children: [
            // İkon ham haliyle yerleştirildi
            AnimatedScale(
              scale: isFocused ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: Icon(
                icon,
                color: accentColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isFocused ? Colors.white : Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}