// lib/features/series/presentation/widgets/series_detail_top_bar.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class MovieDetailTopBar extends StatelessWidget {
  final String title;
  final Color accentColor;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;

  const MovieDetailTopBar({
    super.key,
    required this.title,
    required this.accentColor,
    required this.isFavorite,
    required this.onFavoritePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 28, 8),
      child: Row(
        children: [
          // Sol: Geri Dön Butonu
          AppFocusBorder(
            borderRadius: BorderRadius.circular(8),
            padding: const EdgeInsets.all(6),
            activeColor: accentColor,
            onTap: () => context.pop(),
            child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 6),

          // Orta: Dizi Başlığı
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 16),

          // Sağ: Sabitlenmiş Favori İkonu
          AppFocusBorder(
            borderRadius: BorderRadius.circular(8),
            padding: const EdgeInsets.all(8),
            activeColor: accentColor,
            onTap: onFavoritePressed,
            child: Icon(
              isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
              color: isFavorite ? Colors.redAccent : Colors.white70,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}