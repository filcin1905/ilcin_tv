// lib/features/favorites/presentation/controllers/favorites_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:flutter/foundation.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';

// Seçili filtre ('Tümü', 'Filmler', 'Diziler', 'Canlı TV')
final favoritesFilterProvider = StateProvider.autoDispose<String>((ref) => 'Tümü');

class FavoritesCounts {
  final int total;
  final int movies;
  final int series;
  final int live;

  const FavoritesCounts({
    this.total = 0,
    this.movies = 0,
    this.series = 0,
    this.live = 0,
  });
}

// Favori sayılarını anlık dinleyen provider
final favoritesCountsProvider = StreamProvider.autoDispose<FavoritesCounts>((ref) async* {
  final isar = DatabaseService.db;
  
  await for (final profiles in isar.profileModels.filter().isActivatedEqualTo(true).watch(fireImmediately: true)) {
    if (profiles.isEmpty) {
      yield const FavoritesCounts();
      continue;
    }
    
    final profile = profiles.first;
    final moviesCount = profile.favoriteMovieIds.length;
    final seriesCount = profile.favoriteSeriesIds.length;
    final liveCount = profile.favoriteLiveIds.length;
    final total = moviesCount + seriesCount + liveCount;

    yield FavoritesCounts(
      total: total,
      movies: moviesCount,
      series: seriesCount,
      live: liveCount,
    );
  }
});

// Yerel diskten (DatabaseService) hızlıca favori içerikleri çeken FutureProvider
final favoritesItemsProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, filter) async {
  try {
    final isar = DatabaseService.db;
    final activeProfile = await isar.profileModels
        .filter()
        .isActivatedEqualTo(true)
        .build()
        .findFirst();

    if (activeProfile == null) return [];

    final profileIdStr = activeProfile.id.toString();
    List<Map<String, dynamic>> items = [];

    // 1. Filmler (VOD)
    if (filter == 'Tümü' || filter == 'Filmler') {
      final vodsData = await DatabaseService.readJsonData(profileIdStr, 'vod_streams');
      if (vodsData is List) {
        for (var vod in vodsData) {
          final vodMap = vod is Map<String, dynamic> ? vod : Map<String, dynamic>.from(vod as Map);
          final vodId = vodMap['stream_id']?.toString() ?? vodMap['movie_id']?.toString() ?? '';
          if (activeProfile.favoriteMovieIds.contains(vodId)) {
            items.add(vodMap);
          }
        }
      }
    }

    // 2. Diziler
    if (filter == 'Tümü' || filter == 'Diziler') {
      final seriesData = await DatabaseService.readJsonData(profileIdStr, 'series_list');
      if (seriesData is List) {
        for (var series in seriesData) {
          final seriesMap = series is Map<String, dynamic> ? series : Map<String, dynamic>.from(series as Map);
          final seriesId = seriesMap['series_id']?.toString() ?? '';
          if (activeProfile.favoriteSeriesIds.contains(seriesId)) {
            items.add(seriesMap);
          }
        }
      }
    }

    // 3. Canlı TV
    if (filter == 'Tümü' || filter == 'Canlı TV') {
      final livesData = await DatabaseService.readJsonData(profileIdStr, 'live_streams');
      if (livesData is List) {
        for (var live in livesData) {
          final liveMap = live is Map<String, dynamic> ? live : Map<String, dynamic>.from(live as Map);
          final streamId = liveMap['stream_id']?.toString() ?? '';
          if (activeProfile.favoriteLiveIds.contains(streamId)) {
            items.add(liveMap);
          }
        }
      }
    }

    return items;
  } catch (e) {
    debugPrint('Favori içerikler diskten okunurken hata: $e');
    return [];
  }
});

// --- FAVORİ SİLME/KALDIRMA İŞLEMLERİ İÇİN EKLENEN KONTROLCÜ ---

class FavoritesNotifier extends StateNotifier<AsyncValue<void>> {
  FavoritesNotifier() : super(const AsyncValue.data(null));

  /// Seçilen ID kümesini ilgili filtreye göre favorilerden siler
  Future<void> removeSelectedFavorites(Set<String> selectedIds, String currentFilter) async {
    if (selectedIds.isEmpty) return;
    state = const AsyncValue.loading();
    try {
      final isar = DatabaseService.db;
      final profile = await isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .findFirst();

      if (profile != null) {
        await isar.writeTxn(() async {
          if (currentFilter == 'Filmler' || currentFilter == 'Tümü') {
            final mList = profile.favoriteMovieIds.toList();
            mList.removeWhere((id) => selectedIds.contains(id));
            profile.favoriteMovieIds = mList;
          }
          if (currentFilter == 'Diziler' || currentFilter == 'Tümü') {
            final sList = profile.favoriteSeriesIds.toList();
            sList.removeWhere((id) => selectedIds.contains(id));
            profile.favoriteSeriesIds = sList;
          }
          if (currentFilter == 'Canlı TV' || currentFilter == 'Tümü') {
            final lList = profile.favoriteLiveIds.toList();
            lList.removeWhere((id) => selectedIds.contains(id));
            profile.favoriteLiveIds = lList;
          }
          await isar.profileModels.put(profile);
        });
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      debugPrint('Seçili favorileri silme hatası: $e');
      state = AsyncValue.error(e, st);
    }
  }

  /// Seçili filtredeki (veya tümündeki) TÜM favorileri temizler
  Future<void> clearAllFavorites(String currentFilter) async {
    state = const AsyncValue.loading();
    try {
      final isar = DatabaseService.db;
      final profile = await isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .findFirst();

      if (profile != null) {
        await isar.writeTxn(() async {
          if (currentFilter == 'Filmler' || currentFilter == 'Tümü') {
            profile.favoriteMovieIds = [];
          }
          if (currentFilter == 'Diziler' || currentFilter == 'Tümü') {
            profile.favoriteSeriesIds = [];
          }
          if (currentFilter == 'Canlı TV' || currentFilter == 'Tümü') {
            profile.favoriteLiveIds = [];
          }
          await isar.profileModels.put(profile);
        });
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      debugPrint('Tüm favorileri temizleme hatası: $e');
      state = AsyncValue.error(e, st);
    }
  }
}

final favoritesControllerProvider =
    StateNotifierProvider<FavoritesNotifier, AsyncValue<void>>((ref) {
  return FavoritesNotifier();
});