import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class MainCategoryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;
  final bool autofocus;

  const MainCategoryCard({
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
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      builder: (context, isFocused) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // İkon doğrudan kendi ölçekleme animasyonuyla yerleştirildi
            AnimatedScale(
              scale: isFocused ? 1.18 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: Icon(
                icon,
                size: 64,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isFocused ? Colors.white : Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}