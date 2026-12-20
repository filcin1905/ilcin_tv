// lib/features/series/presentation/providers/series_detail_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/network/api_client.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import 'package:ilcin_tv/core/providers/media_interaction_provider.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';

final selectedSeasonIndexProvider = StateProvider.autoDispose<int>((ref) => 0);

Map<String, dynamic> _cleanEmptySeasons(Map<String, dynamic> data) {
  if (data['seasons'] is List) {
    final seasons = data['seasons'] as List;
    final validSeasons = seasons.where((season) {
      if (season is! Map) return false;

      final sNum = season['season_number']?.toString() ?? season['episode_season']?.toString() ?? '';
      final name = (season['name'] ?? season['title'] ?? '').toString().toLowerCase().trim();

      if (sNum == '0' ||
          sNum.toLowerCase() == 'specials' ||
          name.contains('özel') ||
          name.contains('special') ||
          name.contains('specials')) {
        return false;
      }

      final count = season['episode_count'] ?? season['episodes_count'];

      if (count != null) {
        final parsed = int.tryParse(count.toString()) ?? 1;
        if (parsed <= 0) return false;
      }
      return true;
    }).toList();

    return {...data, 'seasons': validSeasons};
  }
  return data;
}

String formatSeasonTitle(dynamic season, int index) {
  if (season is Map) {
    final rawName = season['name'] ?? season['title'] ?? season['season_number']?.toString() ?? '';
    final nameStr = rawName.toString().trim();
    
    final match = RegExp(r'\d+').firstMatch(nameStr);
    if (match != null) {
      final seasonNumber = match.group(0);
      return '$seasonNumber. Sezon';
    }
    
    if (nameStr.isNotEmpty) {
      return nameStr;
    }
  }
  return '${index + 1}. Sezon';
}

// Dizi detaylarını çeken optimize edilmiş FutureProvider
final seriesDetailProvider = FutureProvider.family.autoDispose<Map<String, dynamic>, Map<String, dynamic>>((ref, series) async {
  Map<String, dynamic> cleanedSeries = _cleanEmptySeasons(series);
  final seriesId = cleanedSeries['series_id'] ?? cleanedSeries['id'] ?? cleanedSeries['stream_id'];

  if (cleanedSeries['info'] is Map) {
    final info = cleanedSeries['info'] as Map<String, dynamic>;
    if (info.containsKey('plot') || info.containsKey('description') || info.containsKey('episodes')) {
      return cleanedSeries;
    }
  }

  try {
    final isar = DatabaseService.db;
    final activeProfile = await isar.profileModels
        .filter()
        .isActivatedEqualTo(true)
        .build()
        .findFirst();

    if (activeProfile == null || seriesId == null) return cleanedSeries;

    final apiClient = ApiClient();
    final detailResult = await apiClient.fetchSeriesInfo(
      serverUrl: activeProfile.url,
      username: activeProfile.username ?? '',
      password: activeProfile.password ?? '',
      seriesId: seriesId,
    );

    if (detailResult != null) {
      final merged = {...cleanedSeries, ...detailResult};
      return _cleanEmptySeasons(merged);
    }
  } catch (e) {
    print('Dizi detay çekme hatası: $e');
  }

  return cleanedSeries;
});

final currentEpisodesProvider = Provider.autoDispose.family<List<dynamic>, Map<String, dynamic>>((ref, series) {
  final seriesAsync = ref.watch(seriesDetailProvider(series));
  final selectedIndex = ref.watch(selectedSeasonIndexProvider);
  List<dynamic> rawEpisodes = [];

  seriesAsync.maybeWhen(
    data: (detailedSeries) {
      final seasonsList = detailedSeries['seasons'] is List ? detailedSeries['seasons'] as List : [];
      final episodesMap = detailedSeries['episodes'];

      if (seasonsList.isNotEmpty && selectedIndex < seasonsList.length) {
        final seasonData = seasonsList[selectedIndex];

        if (seasonData is Map && seasonData['episodes'] is List) {
          rawEpisodes = seasonData['episodes'] as List;
          return;
        }
      }

      if (episodesMap is Map) {
        List<String> candidateKeys = [];

        if (seasonsList.isNotEmpty && selectedIndex < seasonsList.length) {
          final seasonData = seasonsList[selectedIndex];
          if (seasonData is Map) {
            if (seasonData['season_number'] != null) {
              candidateKeys.add(seasonData['season_number'].toString());
            }

            if (seasonData['episode_season'] != null) {
              candidateKeys.add(seasonData['episode_season'].toString());
            }
          }
        }

        candidateKeys.add(selectedIndex.toString());
        candidateKeys.add((selectedIndex + 1).toString());

        for (var key in candidateKeys) {
          if (episodesMap[key] is List) {
            rawEpisodes = episodesMap[key] as List;
            return;
          }
        }

        final availableLists = episodesMap.values.whereType<List>().toList();

        if (selectedIndex < availableLists.length) {
          rawEpisodes = availableLists[selectedIndex];
          return;
        }
      }
    },
    orElse: () {},
  );

  return rawEpisodes.map((ep) {
    if (ep is Map<String, dynamic>) {
      final epId = ep['id']?.toString() ?? ep['episode_id']?.toString() ?? '';
      if (epId.isNotEmpty) {
        final interaction = ref.watch(mediaInteractionProvider((epId, MediaType.series)));
        return {...ep, 'watch_progress': interaction.watchProgress};
      }
    }
    return ep;
  }).toList();
});

class SeriesWatchInfo {
  final double targetProgress;
  final int? lastWatchedSeason;
  final int? lastWatchedEpisode;
  final int? nextWatchSeason;
  final int? nextWatchEpisode;

  const SeriesWatchInfo({
    this.targetProgress = 0.0,
    this.lastWatchedSeason,
    this.lastWatchedEpisode,
    this.nextWatchSeason,
    this.nextWatchEpisode,
  });
}

final seriesWatchInfoProvider = Provider.autoDispose.family<SeriesWatchInfo, Map<String, dynamic>>((ref, series) {
  final seriesAsync = ref.watch(seriesDetailProvider(series));

  return seriesAsync.maybeWhen(
    data: (detailedSeries) {
      final seasonsList = detailedSeries['seasons'] is List ? detailedSeries['seasons'] as List : [];
      final episodesMap = detailedSeries['episodes'];

      List<Map<String, dynamic>> allEpisodesWithMeta = [];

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
            final epNum = int.tryParse(ep['episode_num']?.toString() ?? '') ?? (eIndex + 1);
            final epId = ep['id']?.toString() ?? ep['episode_id']?.toString() ?? '';
            
            allEpisodesWithMeta.add({
              'season': sNum,
              'episode': epNum,
              'id': epId,
            });
          }
        }
      }

      if (allEpisodesWithMeta.isEmpty) return const SeriesWatchInfo();

      int? halfWatchedSeason;
      int? halfWatchedEpisode;
      double? halfWatchedProgress;
      
      int? nextSeason;
      int? nextEpisode;
      double? nextProgress;

      bool foundFirstUnwatched = false;

      for (var epMeta in allEpisodesWithMeta) {
        final epId = epMeta['id'] as String;
        final sNum = epMeta['season'] as int;
        final eNum = epMeta['episode'] as int;

        if (epId.isEmpty) continue;

        final interaction = ref.watch(mediaInteractionProvider((epId, MediaType.series)));
        final progress = interaction.watchProgress;

        if (progress > 0.0 && progress < 0.85) {
          halfWatchedSeason ??= sNum;
          halfWatchedEpisode ??= eNum;
          halfWatchedProgress ??= progress;
        }

        if (!foundFirstUnwatched && progress < 0.85) {
          nextSeason = sNum;
          nextEpisode = eNum;
          nextProgress = progress;
          foundFirstUnwatched = true;
        }
      }

      double targetProgress = 0.0;
      if (halfWatchedSeason != null && halfWatchedEpisode != null) {
        targetProgress = halfWatchedProgress ?? 0.0;
      } else if (nextSeason != null && nextEpisode != null) {
        targetProgress = nextProgress ?? 0.0;
      }

      return SeriesWatchInfo(
        targetProgress: targetProgress,
        lastWatchedSeason: halfWatchedSeason,
        lastWatchedEpisode: halfWatchedEpisode,
        nextWatchSeason: nextSeason,
        nextWatchEpisode: nextEpisode,
      );
    },
    orElse: () => const SeriesWatchInfo(),
  );
});