// lib/features/movies/presentation/screens/movie_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/core/providers/media_interaction_provider.dart';
import '../widgets/movie_backdrop.dart';
import '../widgets/movie_poster.dart';
import '../widgets/movie_action_buttons.dart';
import '../widgets/movie_metadata_panel.dart';
import '../widgets/movie_detail_top_bar.dart';
import '../providers/movie_detail_provider.dart';
import '../controllers/movie_playback_controller.dart';

class MovieDetailScreen extends ConsumerWidget {
  final Map<String, dynamic> movie;
  final Color accentColor;

  const MovieDetailScreen({
    super.key,
    required this.movie,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movieAsync = ref.watch(movieDetailProvider(movie));

    // Güvenli Medya ID Tespiti
    final mediaId = movie['stream_id']?.toString() ?? 
                    movie['id']?.toString() ?? 
                    movie['movie_id']?.toString() ?? '';

    final interactionState = ref.watch(mediaInteractionProvider((mediaId, MediaType.movie)));

    final data = movieAsync.valueOrNull ?? movie;
    final isLoading = movieAsync.isLoading && movieAsync.valueOrNull == null;

    final info = data['info'] is Map ? data['info'] as Map<String, dynamic> : (movie['info'] is Map ? movie['info'] as Map<String, dynamic> : {});

    final title = data['name'] ?? data['title'] ?? movie['name'] ?? movie['title'] ?? 'İsimsiz İçerik';
    final posterUrl = data['stream_icon'] ?? data['cover'] ?? data['poster'] ?? info['movie_image'] ?? movie['stream_icon'] ?? movie['cover'] ?? '';
    
    // Backdrop URL tespiti
    final backdropUrl = _extractBackdropUrl(data, info);

    final cast = data['actors'] ?? info['actors'] ?? movie['actors'] ?? '';
    final description = data['plot'] ?? info['plot'] ?? movie['plot'] ?? '';

    final quality = _detectQuality(data, info, title.toString());
    final duration = info['duration'] ?? info['runtime'] ?? data['duration'] ?? '';
    final containerExtension = info['container_extension'] ?? data['container_extension'] ?? 'mp4';

    return Scaffold(
      backgroundColor: const Color(0xFF14161D),
      body: Stack(
        children: [
          // Arka plan backdrop
          if (backdropUrl.isNotEmpty)
            MovieBackdrop(
              backdropUrl: backdropUrl,
              posterUrl: '',
            ),
          
          SafeArea(
            left: false,
            right: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Modüler Üst Bar (Favori butonu sağa sabitlendi)
                MovieDetailTopBar(
                  title: title.toString(),
                  accentColor: accentColor,
                  isFavorite: interactionState.isFavorite,
                  onFavoritePressed: () {
                    ref.read(mediaInteractionProvider((mediaId, MediaType.movie)).notifier).toggleFavorite();
                  },
                ),
                
                // 2. Ana İçerik Alanı
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(46, 4, 46, 24),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Sol: Orantılı Afiş
                        MoviePoster(posterUrl: posterUrl.toString()),
                        const SizedBox(width: 24),

                        // Sağ Bölüm
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  child: MovieMetadataPanel(
                                    data: data,
                                    isLoading: isLoading,
                                    accentColor: accentColor,
                                    onShowCastModal: () => _showFullTextModal(context, 'Oyuncu Kadrosu', cast.toString()),
                                    onShowDescriptionModal: () => _showFullTextModal(context, 'İçerik Özeti', description.toString()),
                                  ),
                                ),
                              ),

                              // MovieActionButtons çağrılan yer:
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: MovieActionButtons(
                                  mediaId: mediaId,
                                  streamId: movie['stream_id']?.toString() ?? movie['vod_id']?.toString() ?? mediaId,
                                  mediaType: MediaType.movie,
                                  title: title.toString(),
                                  posterUrl: posterUrl.toString(),
                                  accentColor: accentColor,
                                  watchProgress: interactionState.watchProgress,
                                  containerExtension: containerExtension.toString(),
                                  quality: quality.toString().isNotEmpty ? quality.toString() : null,
                                  duration: duration.toString().isNotEmpty ? duration.toString() : null,
                                  onWatchPressed: () {
                                    FocusManager.instance.primaryFocus?.unfocus();
                                    final streamId = movie['stream_id']?.toString() ?? movie['vod_id']?.toString() ?? mediaId;
                                    final playTitle = movie['name'] ?? movie['title'] ?? 'Film';

                                    MoviePlaybackController.launchPlayer(
                                      context: context,
                                      mediaId: mediaId,
                                      title: playTitle,
                                      streamId: streamId,
                                      mediaType: MediaType.movie,
                                      containerExtension: containerExtension.toString(),
                                      accentColor: accentColor,
                                      // EKLENEN PARAMETRELER:
                                      posterUrl: movie['stream_icon']?.toString() ?? movie['cover']?.toString() ?? '',
                                      quality: quality.toString().isNotEmpty ? quality.toString() : null,
                                      duration: duration.toString().isNotEmpty ? duration.toString() : null,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. Yüklenme Katmanı
          if (isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.35),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D212C).withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF2C3141),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(
                        color: accentColor,
                        strokeWidth: 3.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- Sınıf Seviyesinde Akıllı Kalite Tespiti Metodu ---
  String _detectQuality(Map data, Map info, String movieTitle) {
    final apiQuality = info['quality'] ?? info['video_resolution'] ?? data['quality'];
    if (apiQuality != null && apiQuality.toString().trim().isNotEmpty) {
      return apiQuality.toString().trim();
    }

    final upperTitle = movieTitle.toUpperCase();
    if (upperTitle.contains('4K') || upperTitle.contains('UHD')) {
      return '4K';
    } else if (upperTitle.contains('1080P') || upperTitle.contains('FHD')) {
      return '1080p';
    } else if (upperTitle.contains('720P') || upperTitle.contains('HD')) {
      return '720p';
    } else if (upperTitle.contains('3D')) {
      return '3D';
    }

    return '';
  }

  String _extractBackdropUrl(Map data, Map info) {
    final possibleKeys = [
      info['backdrop_path'],
      info['backdrop'],
      info['background'],
      info['fanart'],
      data['backdrop_path'],
      data['backdrop'],
    ];

    for (var val in possibleKeys) {
      if (val != null) {
        if (val is String && val.trim().isNotEmpty) {
          return val.trim();
        } else if (val is List && val.isNotEmpty) {
          final firstItem = val.first?.toString();
          if (firstItem != null && firstItem.trim().isNotEmpty) {
            return firstItem.trim();
          }
        }
      }
    }
    return '';
  }

  void _showFullTextModal(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1D212C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF2C3141), width: 1),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Text(content, style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}