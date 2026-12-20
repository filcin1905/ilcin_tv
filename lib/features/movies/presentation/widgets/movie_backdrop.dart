import 'package:flutter/material.dart';

class MovieBackdrop extends StatelessWidget {
  final String? backdropUrl; // Sunucudan gelen yatay arkaplan görseli (Örn: backdrop_path)
  final String posterUrl;   // Yedek olarak dikey poster görseli

  const MovieBackdrop({
    super.key,
    this.backdropUrl,
    required this.posterUrl,
  });

  @override
  Widget build(BuildContext context) {
    // Önce varsa yatay arkaplanı seç, yoksa postere düş
    final imageUrl = (backdropUrl != null && backdropUrl!.trim().isNotEmpty)
        ? backdropUrl!
        : posterUrl;

    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0.30, // Çok sönük kalmaması için opaklığı artırdık
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFF14161D),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF14161D).withValues(alpha: 0.3), // Üst kısmı daha ferah bıraktık
                  const Color(0xFF14161D).withValues(alpha: 0.85), // Alt kısım yazılar okunsun diye hafif koyu
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}