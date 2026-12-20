// core/player/overlay/widgets/player_episode_modal.dart

import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import './app_focus_effect.dart';

class PlayerEpisodeModal extends StatefulWidget {
  final Map<String, dynamic> detailedSeries;
  final int currentSeasonNumber;
  final int currentEpisodeNumber;
  final Color accentColor;
  final Function(int seasonNumber, String episodeId, String streamUrl, String title) onSelected;
  final VoidCallback? onInteraction;

  const PlayerEpisodeModal({
    super.key,
    required this.detailedSeries,
    required this.currentSeasonNumber,
    required this.currentEpisodeNumber,
    required this.accentColor,
    required this.onSelected,
    this.onInteraction,
  });

  @override
  State<PlayerEpisodeModal> createState() => _PlayerEpisodeModalState();
}

class _PlayerEpisodeModalState extends State<PlayerEpisodeModal> {
  late int _selectedSeasonNum;

  @override
  void initState() {
    super.initState();
    _selectedSeasonNum = widget.currentSeasonNumber;
  }

  // 1. Oynatıcıdan gelen güncel sezon değişimlerini modal state'ine anında yansıtıyoruz
  @override
  void didUpdateWidget(PlayerEpisodeModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentSeasonNumber != widget.currentSeasonNumber) {
      setState(() {
        _selectedSeasonNum = widget.currentSeasonNumber;
      });
    }
  }

  Future<String> _buildStreamUrl(String epId, String extension, String directSource) async {
    if (directSource.isNotEmpty) return directSource;
    if (epId.isEmpty) return '';

    try {
      final isar = DatabaseService.db;
      final activeProfile = await isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .build()
          .findFirst();

      if (activeProfile != null) {
        final serverUrl = activeProfile.url;
        final username = activeProfile.username ?? '';
        final password = activeProfile.password ?? '';

        final formattedServerUrl = serverUrl.endsWith('/') 
            ? serverUrl.substring(0, serverUrl.length - 1) 
            : serverUrl;
        
        final ext = extension.isNotEmpty ? extension : 'mp4';
        final cleanId = epId.contains('.') ? epId.split('.').first : epId;

        return '$formattedServerUrl/series/$username/$password/$cleanId.$ext';
      }
    } catch (e) {
      debugPrint('Modal Stream URL oluşturma hatası: $e');
    }

    return epId.contains('.') ? epId : '$epId.$extension';
  }

  @override
  Widget build(BuildContext context) {
    final seasonsList = widget.detailedSeries['seasons'] is List ? widget.detailedSeries['seasons'] as List : [];
    final episodesMap = widget.detailedSeries['episodes'];

    List<dynamic> modalEpisodes = [];

    if (episodesMap is Map) {
      final key = _selectedSeasonNum.toString();
      if (episodesMap[key] is List) {
        modalEpisodes = episodesMap[key] as List;
      }
    }

    if (modalEpisodes.isEmpty && seasonsList.isNotEmpty) {
      final selectedSeasonData = seasonsList.firstWhere(
        (s) => s is Map && (s['season_number']?.toString() == _selectedSeasonNum.toString() || s['episode_season']?.toString() == _selectedSeasonNum.toString()),
        orElse: () => null,
      );

      if (selectedSeasonData is Map && selectedSeasonData['episodes'] is List) {
        modalEpisodes = selectedSeasonData['episodes'] as List;
      }
    }

    if (modalEpisodes.isEmpty && episodesMap is Map) {
      for (var entry in episodesMap.entries) {
        if (entry.value is List && (entry.value as List).isNotEmpty) {
          modalEpisodes = entry.value as List;
          break;
        }
      }
    }

    final screenWidth = MediaQuery.of(context).size.width;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.pop(context),
      child: Center(
        child: GestureDetector(
          onTap: () {},
          child: Container(
            width: screenWidth * 0.95,
            height: 230,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white12, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 25,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 36,
                  child: Center(
                    child: ListView.separated(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.zero,
                      itemCount: seasonsList.isNotEmpty 
                          ? seasonsList.length 
                          : (episodesMap is Map ? episodesMap.keys.length : 1),
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        int sNum = index + 1;
                        if (seasonsList.isNotEmpty && seasonsList[index] is Map) {
                          final season = seasonsList[index] as Map;
                          sNum = int.tryParse(season['season_number']?.toString() ?? season['episode_season']?.toString() ?? '') ?? (index + 1);
                        } else if (episodesMap is Map) {
                          final keys = episodesMap.keys.toList();
                          sNum = int.tryParse(keys[index].toString()) ?? (index + 1);
                        }

                        final isSelected = sNum == _selectedSeasonNum;

                        return AppFocusEffect(
                          accentColor: widget.accentColor,
                          borderRadius: BorderRadius.circular(8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          onTap: () => setState(() => _selectedSeasonNum = sNum),
                          child: Text(
                            'Sezon $sNum',
                            style: TextStyle(
                              color: isSelected ? widget.accentColor : Colors.white70,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Expanded(
                  child: modalEpisodes.isEmpty
                      ? const Center(
                          child: Text(
                            'Bu sezona ait bölüm bulunamadı',
                            style: TextStyle(color: Colors.white54, fontSize: 13),
                          ),
                        )
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.zero,
                          itemCount: modalEpisodes.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final ep = modalEpisodes[index];
                            if (ep is! Map) return const SizedBox.shrink();

                            final epNum = int.tryParse(ep['episode_num']?.toString() ?? '') ?? (index + 1);
                            final epId = ep['id']?.toString() ?? ep['episode_id']?.toString() ?? '';
                            final epTitle = ep['title']?.toString() ?? '';
                            final coverImage = ep['cover_big']?.toString() ?? ep['info']?['movie_image']?.toString() ?? '';

                            final extension = ep['container_extension']?.toString() ?? 'mp4';
                            final directSource = ep['direct_source']?.toString() ?? '';

                            // 2. Eşleşme kontrolü hem sezon hem de bölüm numarası/ID bazında kesinleştirildi
                            final isCurrent = widget.currentSeasonNumber.toString() == _selectedSeasonNum.toString() && 
                                              epNum.toString() == widget.currentEpisodeNumber.toString();

                            return GestureDetector(
                              onTap: () async {
                                Navigator.pop(context);
                                final fullUrl = await _buildStreamUrl(epId, extension, directSource);
                                widget.onSelected(_selectedSeasonNum, epId, fullUrl, epTitle);
                              },
                              child: Container(
                                width: 190,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(12),
                                  border: isCurrent ? Border.all(color: widget.accentColor, width: 2) : null,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            coverImage.isNotEmpty
                                                ? Image.network(
                                                    coverImage,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, __, ___) => _buildPlaceholder(),
                                                  )
                                                : _buildPlaceholder(),
                                            if (isCurrent)
                                              Container(
                                                color: Colors.black.withValues(alpha: 0.45),
                                                child: Center(
                                                  child: Icon(Icons.play_arrow_rounded, color: widget.accentColor, size: 36),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                      child: Text(
                                        epTitle.isNotEmpty ? '$epNum. Bölüm - $epTitle' : '$epNum. Bölüm',
                                        style: TextStyle(
                                          color: isCurrent ? widget.accentColor : Colors.white,
                                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                                          fontSize: 11,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.white12,
      alignment: Alignment.center,
      child: const Icon(Icons.movie_rounded, color: Colors.white24, size: 32),
    );
  }
}