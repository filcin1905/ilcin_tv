import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CachedPosterImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const CachedPosterImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildPlaceholder();
    }

    return CachedNetworkImage(
      imageUrl: imageUrl!,
      width: width,
      height: height,
      fit: fit,

      memCacheWidth: 300, 
      filterQuality: FilterQuality.low,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (context, url) => Container(
        color: const Color(0xFF151922),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white24),
          ),
        ),
      ),
      errorWidget: (context, url, error) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF151922),
      child: const Icon(
        Icons.movie_creation_outlined,
        color: Colors.white30,
        size: 28,
      ),
    );
  }
}