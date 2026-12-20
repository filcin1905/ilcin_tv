
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import './app_focus_effect.dart';
import 'player_episode_modal.dart';

class PlayerEpisodeControls extends StatelessWidget {
  final Color accentColor;
  final Map<String, dynamic> seriesData;
  final int currentSeasonNumber;
  final int currentEpisodeNumber;
  final Function(int seasonNumber, String episodeId, String videoUrl, String episodeTitle) onEpisodeChanged;
  final VoidCallback? onInteraction;

  const PlayerEpisodeControls({
    super.key,
    required this.accentColor,
    required this.seriesData,
    required this.currentSeasonNumber,
    required this.currentEpisodeNumber,
    required this.onEpisodeChanged,
    this.onInteraction,
  });

  /// Xtream API standartlarına uygun tam akış URL'sini oluşturan yardımcı metot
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

        // Tam Xtream Seri Akış URL'si: server/series/user/pass/id.ext
        return '$formattedServerUrl/series/$username/$password/$cleanId.$ext';
      }
    } catch (e) {
      debugPrint('Stream URL oluşturma hatası: $e');
    }

    // Fallback
    return epId.contains('.') ? epId : '$epId.$extension';
  }

  @override
  Widget build(BuildContext context) {
    final seasonsList = seriesData['seasons'] is List ? seriesData['seasons'] as List : [];
    final episodesMap = seriesData['episodes'];

    List<Map<String, dynamic>> flatEpisodes = [];

    if (seasonsList.isNotEmpty) {
      for (int sIndex = 0; sIndex < seasonsList.length; sIndex++) {
        final seasonData = seasonsList[sIndex];
        if (seasonData is! Map) continue;
        
        final sNum = int.tryParse(seasonData['season_number']?.toString() ?? seasonData['episode_season']?.toString() ?? '') ?? (sIndex + 1);
        
        List eps = [];
        if (seasonData['episodes'] is List) {
          eps = seasonData['episodes'] as List;
        } else if (episodesMap is Map) {
          final key1 = sNum.toString();
          final key2 = sIndex.toString();
          if (episodesMap[key1] is List) {
            eps = episodesMap[key1] as List;
          } else if (episodesMap[key2] is List) {
            eps = episodesMap[key2] as List;
          }
        }

        for (int eIndex = 0; eIndex < eps.length; eIndex++) {
          final ep = eps[eIndex];
          if (ep is Map<String, dynamic>) {
            final epId = ep['id']?.toString() ?? ep['episode_id']?.toString() ?? '';
            final epNum = int.tryParse(ep['episode_num']?.toString() ?? '') ?? (eIndex + 1);
            final epTitle = ep['title']?.toString() ?? '';
            
            final extension = ep['container_extension']?.toString() ?? 'mp4';
            final directSource = ep['direct_source']?.toString() ?? '';

            flatEpisodes.add({
              'season': sNum,
              'episode': epNum,
              'id': epId,
              'title': epTitle,
              'extension': extension,
              'directSource': directSource,
            });
          }
        }
      }
    } else if (episodesMap is Map) {
      episodesMap.forEach((seasonKey, epsList) {
        final sNum = int.tryParse(seasonKey) ?? 1;
        if (epsList is List) {
          for (int eIndex = 0; eIndex < epsList.length; eIndex++) {
            final ep = epsList[eIndex];
            if (ep is Map<String, dynamic>) {
              final epId = ep['id']?.toString() ?? ep['episode_id']?.toString() ?? '';
              final epNum = int.tryParse(ep['episode_num']?.toString() ?? '') ?? (eIndex + 1);
              final epTitle = ep['title']?.toString() ?? '';
              
              final extension = ep['container_extension']?.toString() ?? 'mp4';
              final directSource = ep['direct_source']?.toString() ?? '';

              flatEpisodes.add({
                'season': sNum,
                'episode': epNum,
                'id': epId,
                'title': epTitle,
                'extension': extension,
                'directSource': directSource,
              });
            }
          }
        }
      });
    }

    final currentIndex = flatEpisodes.indexWhere(
      (ep) => ep['season'] == currentSeasonNumber && ep['episode'] == currentEpisodeNumber,
    );

    final hasPrevious = currentIndex > 0;
    final hasNext = currentIndex != -1 && currentIndex < flatEpisodes.length - 1;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasPrevious) ...[
          AppFocusEffect(
            accentColor: accentColor,
            borderRadius: BorderRadius.circular(8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            onTap: () async {
              onInteraction?.call();
              final prev = flatEpisodes[currentIndex - 1];
              final fullUrl = await _buildStreamUrl(
                prev['id'] as String, 
                prev['extension'] as String, 
                prev['directSource'] as String,
              );
              onEpisodeChanged(
                prev['season'] as int,
                prev['id'] as String,
                fullUrl,
                prev['title'] as String,
              );
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.skip_previous_rounded, color: Colors.white, size: 18),
                SizedBox(width: 4),
                Text('Önceki', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],

        AppFocusEffect(
          accentColor: accentColor,
          borderRadius: BorderRadius.circular(8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          onTap: () {
            onInteraction?.call();
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              useSafeArea: false,
              builder: (context) => PlayerEpisodeModal(
                detailedSeries: seriesData,
                currentSeasonNumber: currentSeasonNumber,
                currentEpisodeNumber: currentEpisodeNumber,
                accentColor: accentColor,
                onSelected: (sNum, epId, url, title) {
                  onEpisodeChanged(sNum, epId, url, title);
                },
                onInteraction: onInteraction,
              ),
            );
          },
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.list_rounded, color: Colors.white, size: 18),
              SizedBox(width: 4),
              Text('Bölümler', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),

        if (hasNext) ...[
          const SizedBox(width: 8),
          AppFocusEffect(
            accentColor: accentColor,
            borderRadius: BorderRadius.circular(8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            onTap: () async {
              onInteraction?.call();
              final next = flatEpisodes[currentIndex + 1];
              final fullUrl = await _buildStreamUrl(
                next['id'] as String, 
                next['extension'] as String, 
                next['directSource'] as String,
              );
              onEpisodeChanged(
                next['season'] as int,
                next['id'] as String,
                fullUrl,
                next['title'] as String,
              );
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Sonraki', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                SizedBox(width: 4),
                Icon(Icons.skip_next_rounded, color: Colors.white, size: 18),
              ],
            ),
          ),
        ],
      ],
    );
  }
}