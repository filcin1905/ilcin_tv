// series/presentation/widgets/series_backdrop.dart

import 'package:flutter/material.dart';

class SeriesBackdrop extends StatelessWidget {
  final String? backdropUrl; // Sunucudan gelen yatay arkaplan görseli
  final String posterUrl;   // Yedek olarak dikey poster görseli

  const SeriesBackdrop({
    super.key,
    this.backdropUrl,
    required this.posterUrl,
  });

  @override
  Widget build(BuildContext context) {
    // Geçerli URL tespiti (Boş string veya null kontrolü)
    final hasBackdrop = backdropUrl != null && backdropUrl!.trim().isNotEmpty;
    final hasPoster = posterUrl.trim().isNotEmpty;
    
    final imageUrl = hasBackdrop ? backdropUrl!.trim() : (hasPoster ? posterUrl.trim() : '');

    return Stack(
      children: [
        // 1. Arka Plan Görseli
        Positioned.fill(
          child: Opacity(
            opacity: 0.30,
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFF14161D),
                    ),
                  )
                : Container(
                    color: const Color(0xFF14161D),
                  ),
          ),
        ),

        // 2. Karartma / Gradyan Katmanı (Yazıların okunabilirliği için)
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF14161D).withValues(alpha: 0.3), // Üst kısım ferah
                  const Color(0xFF14161D).withValues(alpha: 0.85), // Alt kısım koyu
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}