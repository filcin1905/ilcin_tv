// lib/features/continue_watching/presentation/screens/continue_watching_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilcin_tv/core/constants/app_colors.dart';
import 'package:ilcin_tv/core/widgets/list_view/media_progress_tile.dart';
import 'package:ilcin_tv/core/widgets/list_view/section_sidebar.dart';
import 'package:ilcin_tv/core/widgets/list_view/section_header.dart';
import 'package:ilcin_tv/features/auth/providers/active_profile_provider.dart';
import 'package:ilcin_tv/core/utils/app_dialogs.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/features/movies/presentation/controllers/movie_playback_controller.dart';
import 'package:ilcin_tv/features/series/presentation/controllers/series_playback_controller.dart';
import 'package:ilcin_tv/core/providers/media_interaction_provider.dart';
import '../controllers/continue_watching_notifier.dart';

class ContinueWatchingScreen extends ConsumerStatefulWidget {
  const ContinueWatchingScreen({super.key});

  @override
  ConsumerState<ContinueWatchingScreen> createState() => _ContinueWatchingScreenState();
}

class _ContinueWatchingScreenState extends ConsumerState<ContinueWatchingScreen> {
  String _selectedFilter = 'Tümü'; // 'Tümü', 'Filmler', 'Diziler'
  
  // Çoklu Seçim Modu State Değişkenleri
  bool _isSelectionMode = false;
  final Set<String> _selectedItemIds = {};

  /// Saniyeleri HH:MM:SS veya MM:SS formatına çeviren yardımcı fonksiyon
  String _formatDuration(int totalSeconds) {
    if (totalSeconds <= 0) return '00:00';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  /// Metin veya saat formatındaki süre bilgisini saniyeye çeviren yardımcı fonksiyon
  int _parseDurationToSeconds(String? durationStr) {
    if (durationStr == null || durationStr.isEmpty) return 0;
    
    final directInt = int.tryParse(durationStr);
    if (directInt != null) {
      return directInt * 60;
    }

    if (durationStr.contains(':')) {
      final parts = durationStr.split(':').map((e) => int.tryParse(e) ?? 0).toList();
      if (parts.length == 3) {
        return parts[0] * 3600 + parts[1] * 60 + parts[2];
      } else if (parts.length == 2) {
        return parts[0] * 60 + parts[1];
      }
    }

    final numbers = RegExp(r'\d+').allMatches(durationStr).map((m) => int.parse(m.group(0)!)).toList();
    if (numbers.isNotEmpty) {
      return numbers.first * 60;
    }

    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final activeProfileAsync = ref.watch(activeProfileStreamProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.background,
      body: SafeArea(
        left: false,
        right: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: activeProfileAsync.when(
            data: (activeProfile) {
              if (activeProfile == null) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.continueWatching),
                );
              }

              final profileId = activeProfile.id.toString();
              final itemsAsync = ref.watch(continueWatchingStreamProvider(profileId));

              return itemsAsync.when(
                data: (items) {
                  final totalCount = items.length;
                  final movieCount = items.where((i) => i.mediaType == 'movie').length;
                  final seriesCount = items.where((i) => i.mediaType == 'series').length;

                  final filteredItems = items.where((item) {
                    if (_selectedFilter == 'Filmler') return item.mediaType == 'movie';
                    if (_selectedFilter == 'Diziler') return item.mediaType == 'series';
                    return true;
                  }).toList();
                  
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. SOL PANEL (Sidebar)
                      SectionSidebar(
                        title: 'İZLEMEYE DEVAM',
                        selectedFilter: _selectedFilter,
                        accentColor: AppColors.continueWatching,
                        showStorageCard: false,
                        totalCount: totalCount,
                        movieCount: movieCount,
                        seriesCount: seriesCount,
                        onFilterChanged: (filter) => setState(() {
                          _selectedFilter = filter;
                          _selectedItemIds.clear(); // Filtre değiştiğinde seçimleri temizle
                        }),
                        onBackPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 10),

                      // 2. SAĞ TARAF (SectionHeader + Liste Görünümü)
                      Expanded(
                        child: Column(
                          children: [
                            // Çoklu Seçim Destekli Ortak SectionHeader
                            SectionHeader(
                              title: _selectedFilter,
                              accentColor: AppColors.continueWatching,
                              isSelectionMode: _isSelectionMode,
                              selectedCount: _selectedItemIds.length,
                              onToggleSelectionMode: () {
                                setState(() {
                                  _isSelectionMode = !_isSelectionMode;
                                  _selectedItemIds.clear();
                                });
                              },
                             
                              onBatchActionPressed: () {
                                AppDialogs.showConfirmDialog(
                                  context,
                                  title: 'Seçilenleri Kaldır',
                                  content: '${_selectedItemIds.length} içerik izlemeye devam listesinden kaldırılacak. Emin misiniz?',
                                  confirmText: 'Kaldır',
                                  confirmColor: Colors.redAccent,
                                  onConfirm: () async {
                                    for (final mediaId in _selectedItemIds) {
                                      await ContinueWatchingController.removeItem(mediaId);
                                    }
                                    setState(() {
                                      _isSelectionMode = false;
                                      _selectedItemIds.clear();
                                    });
                                  },
                                );
                              },
                              onMenuSelected: (value) {
                                if (value == 'clear_all') {
                                  AppDialogs.showConfirmDialog(
                                    context,
                                    title: 'Tümünü Kaldır',
                                    content: 'İzlemeye devam listesindeki tüm içerikler kaldırılacak. Emin misiniz?',
                                    confirmText: 'Tümünü Kaldır',
                                    confirmColor: Colors.redAccent,
                                    onConfirm: () async {
                                      // Tümünü temizleme mantığı buraya eklenebilir
                                    },
                                  );
                                }
                              },
                              menuItems: [
                                const PopupMenuItem<String>(
                                  value: 'clear_all',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_sweep_rounded, color: Colors.redAccent, size: 16),
                                      SizedBox(width: 8),
                                      Text('Tümünü Kaldır', style: TextStyle(color: Colors.white, fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: filteredItems.isEmpty
                                  ? const Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.play_circle_outline_rounded, size: 56, color: Colors.white24),
                                          SizedBox(height: 12),
                                          Text(
                                            'Henüz yarım kalan içerik bulunmuyor.',
                                            style: TextStyle(color: Colors.white54, fontSize: 14),
                                          ),
                                        ],
                                      ),
                                    )
                                  : ListView.separated(
                                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                                      itemCount: filteredItems.length,
                                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                                      itemBuilder: (context, index) {
                                        final item = filteredItems[index];

                                        final watchedSecs = item.lastPositionSeconds;
                                        final totalSecs = _parseDurationToSeconds(item.duration);
                                        
                                        String timeInfo;
                                        if (totalSecs > 0) {
                                          timeInfo = '${_formatDuration(watchedSecs)} / ${_formatDuration(totalSecs)}';
                                        } else if (watchedSecs > 0) {
                                          timeInfo = _formatDuration(watchedSecs);
                                        } else {
                                          timeInfo = item.duration ?? 'Süre bilgisi yok';
                                        }

                                        final mediaTypeEnum = item.mediaType == 'movie' ? MediaType.movie : MediaType.series;
                                        final isSelected = _selectedItemIds.contains(item.mediaId);

                                        return MediaProgressTile(
                                          title: item.title,
                                          posterUrl: item.posterUrl,
                                          localPosterPath: item.localPosterPath,
                                          mediaType: item.mediaType,
                                          quality: item.quality,
                                          duration: null,
                                          secondaryInfo: timeInfo,
                                          seasonNumber: item.seasonNumber,
                                          episodeNumber: item.episodeNumber,
                                          progress: item.progress,
                                          isProgressActive: true,
                                          accentColor: AppColors.continueWatching,
                                          isSelected: isSelected,
                                          isSelectionMode: _isSelectionMode,
                                          onTap: () async {
                                            if (_isSelectionMode) {
                                              // Seçim modundaysak karta basıldığında seçimi aç/kapat
                                              setState(() {
                                                if (isSelected) {
                                                  _selectedItemIds.remove(item.mediaId);
                                                } else {
                                                  _selectedItemIds.add(item.mediaId);
                                                }
                                              });
                                            } else {
                                              // Normal moddaysak oynatıcıyı aç
                                              if (item.mediaType == 'movie') {
                                                await MoviePlaybackController.launchPlayer(
                                                  context: context,
                                                  mediaId: item.mediaId,
                                                  title: item.title,
                                                  streamId: item.mediaId,
                                                  mediaType: MediaType.movie,
                                                  accentColor: AppColors.continueWatching,
                                                  posterUrl: item.posterUrl,
                                                  localPosterPath: item.localPosterPath,
                                                  quality: item.quality,
                                                  duration: item.duration,
                                                );
                                              } else {
                                                final targetEpisodeId = item.episodeId ?? '';

                                                if (targetEpisodeId.isEmpty) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('Bu bölümün ID bilgisi bulunamadı, lütfen dizi detayından seçin.')),
                                                  );
                                                } else {
                                                  await SeriesPlaybackController.launchPlayer(
                                                    context: context,
                                                    episodeId: targetEpisodeId,          
                                                    seriesId: item.mediaId,              
                                                    seasonNumber: item.seasonNumber,
                                                    episodeNumber: item.episodeNumber,
                                                    title: item.title,
                                                    streamId: targetEpisodeId,          
                                                    mediaType: MediaType.series,
                                                    accentColor: AppColors.continueWatching,
                                                    posterUrl: item.posterUrl,
                                                    localPosterPath: item.localPosterPath,
                                                    quality: item.quality,
                                                    duration: item.duration,
                                                  );
                                                }
                                              }

                                              if (mounted) {
                                                ref.invalidate(mediaInteractionProvider((item.mediaId, mediaTypeEnum)));
                                                if (item.episodeId != null && item.episodeId!.isNotEmpty) {
                                                  ref.invalidate(mediaInteractionProvider((item.episodeId!, mediaTypeEnum)));
                                                }
                                              }
                                            }
                                          },
        
                                      
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.continueWatching)),
                error: (e, _) => Center(child: Text('Hata: $e', style: const TextStyle(color: Colors.redAccent))),
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.continueWatching),
            ),
            error: (error, stack) => Center(
              child: Text(
                'Hata: $error',
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ),
        ),
      ),
    );
  }
}