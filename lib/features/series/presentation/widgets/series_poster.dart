import 'package:flutter/material.dart';

class SeriesPoster extends StatelessWidget {
  final String posterUrl;

  const SeriesPoster({
    super.key,
    required this.posterUrl,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2 / 3, // Sinema afişleri için kusursuz ve sabit 2:3 oranı
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1D212C),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Image.network(
            posterUrl,
            fit: BoxFit.cover, // Oran 2:3 sabit olduğu için cover artık bozulma yapmaz, tam oturur
            errorBuilder: (context, error, stackTrace) => const Center(
              child: Icon(Icons.movie_rounded, size: 42, color: Colors.white54),
            ),
          ),
        ),
      ),
    );
  }
}