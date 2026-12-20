import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/storage/database_service.dart';
import '../../auth/data/models/profile_model.dart';

/// Senkronizasyon Durum Modeli
class SyncState {
  final bool isLiveSyncing;
  final bool isMoviesSyncing;
  final bool isSeriesSyncing;

  // Gerçek Veri Sayıları
  final int liveCount;
  final int moviesCount;
  final int seriesCount;
  final String? error;

  const SyncState({
    this.isLiveSyncing = false,
    this.isMoviesSyncing = false,
    this.isSeriesSyncing = false,
    this.liveCount = 0,
    this.moviesCount = 0,
    this.seriesCount = 0,
    this.error,
  });

  bool get isSyncing => isLiveSyncing || isMoviesSyncing || isSeriesSyncing;

  // Toplam Kartı İçin Anlık Toplam Sayı
  int get totalCount => liveCount + moviesCount + seriesCount;

  bool get isLiveWaiting => false;
  bool get isMoviesWaiting => isLiveSyncing;
  bool get isSeriesWaiting => isLiveSyncing || isMoviesSyncing;

  SyncState copyWith({
    bool? isLiveSyncing,
    bool? isMoviesSyncing,
    bool? isSeriesSyncing,
    int? liveCount,
    int? moviesCount,
    int? seriesCount,
    String? error,
  }) {
    return SyncState(
      isLiveSyncing: isLiveSyncing ?? this.isLiveSyncing,
      isMoviesSyncing: isMoviesSyncing ?? this.isMoviesSyncing,
      isSeriesSyncing: isSeriesSyncing ?? this.isSeriesSyncing,
      liveCount: liveCount ?? this.liveCount,
      moviesCount: moviesCount ?? this.moviesCount,
      seriesCount: seriesCount ?? this.seriesCount,
      error: error,
    );
  }
}

/// Sync Controller Provider
final syncControllerProvider =
    NotifierProvider<SyncController, SyncState>(SyncController.new);

class SyncController extends Notifier<SyncState> {
  final ApiClient _apiClient = ApiClient();

  @override
  SyncState build() {
    Future.microtask(() => loadCountsFromDisk());
    return const SyncState();
  }

  Future<void> loadCountsFromDisk() async {
    try {
      final isar = DatabaseService.db;
      final activeProfile = await isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .findFirst();

      if (activeProfile == null) return;

      final profileId = activeProfile.id.toString();

      final liveData = await DatabaseService.readJsonData(profileId, 'live_streams');
      final moviesData = await DatabaseService.readJsonData(profileId, 'vod_streams');
      final seriesData = await DatabaseService.readJsonData(profileId, 'series_list');

      state = state.copyWith(
        liveCount: (liveData is List) ? liveData.length : 0,
        moviesCount: (moviesData is List) ? moviesData.length : 0,
        seriesCount: (seriesData is List) ? seriesData.length : 0,
      );
    } catch (e) {
      print('Disk okuma hatası: $e');
    }
  }

  Future<void> syncActiveProfile() async {
    if (state.isSyncing) return;

    final isar = DatabaseService.db;
    final activeProfile = await isar.profileModels
        .filter()
        .isActivatedEqualTo(true)
        .findFirst();

    if (activeProfile == null) return;

    final profileIdStr = activeProfile.id.toString();
    final url = activeProfile.url;
    final username = activeProfile.username ?? '';
    final password = activeProfile.password ?? '';

    // ==========================================
    // BAŞLANGIÇ: TÜM SAYILARI EN BAŞTA 0'A ÇEKİYORUZ
    // ==========================================
    // Böylece Toplam Kartı 0'dan başlayacak ve çekilen her kategoriyle
    // (Canlı TV -> Film -> Dizi) üzerine toplayarak artacaktır.
    state = state.copyWith(
      error: null,
      liveCount: 0,
      moviesCount: 0,
      seriesCount: 0,
    );

    // 0. BİTİŞ TARİHİNİ SUNUCUDAN GÜNCELLEME (Xtream)
    if (activeProfile.type == 'xtream') {
      try {
        final userInfoResponse = await _apiClient.fetchUserInfo(
          serverUrl: url,
          username: username,
          password: password,
        );

        if (userInfoResponse != null) {
          final Map<String, dynamic> userInfo = userInfoResponse.containsKey('user_info') && userInfoResponse['user_info'] is Map
              ? Map<String, dynamic>.from(userInfoResponse['user_info'])
              : Map<String, dynamic>.from(userInfoResponse);

          final rawExp = userInfo['exp_date'];
          final String? newExpDate = rawExp?.toString();

          await isar.writeTxn(() async {
            final updatedModel = activeProfile.copyWith(expDate: newExpDate);
            await isar.profileModels.put(updatedModel);
          });
        }
      } catch (e) {
        print('Bitiş tarihi güncelleme hatası: $e');
      }
    }

    // Toplu kategori verilerini çekiyoruz
    Map<String, dynamic> allXtreamData = {};
    try {
      allXtreamData = await _apiClient.fetchAllXtreamData(
        serverUrl: url,
        username: username,
        password: password,
      );
    } catch (e) {
      print('Genel veri çekme hatası: $e');
    }

    // ==========================================
    // 1. CANLI TV SENKRONİZASYONU
    // ==========================================
    try {
      state = state.copyWith(isLiveSyncing: true);

      final liveCategories = allXtreamData['live_categories'] is List 
          ? allXtreamData['live_categories'] as List 
          : [];
          
      final liveStreams = await _apiClient.fetchLiveStreams(
        serverUrl: url, 
        username: username, 
        password: password,
      );

      if (liveCategories.isNotEmpty && liveStreams.isNotEmpty) {
        final Map<String, int> counts = {};
        for (var live in liveStreams) {
          final catId = live['category_id']?.toString() ?? '';
          if (catId.isNotEmpty) {
            counts[catId] = (counts[catId] ?? 0) + 1;
          }
        }

        for (var cat in liveCategories) {
          if (cat is Map) {
            final catId = cat['category_id']?.toString() ?? '';
            cat['count'] = counts[catId] ?? 0;
          }
        }
      }

      if (liveCategories.isNotEmpty) {
        await DatabaseService.saveJsonData(profileIdStr, 'live_categories', liveCategories);
      }

      if (liveStreams.isNotEmpty) {
        await DatabaseService.saveJsonData(profileIdStr, 'live_streams', liveStreams);
        // Canlı TV tamamlandı -> Toplam kartına eklendi
        state = state.copyWith(liveCount: liveStreams.length);
      }
    } catch (e) {
      print('Canlı TV senkronizasyon hatası: $e');
      state = state.copyWith(error: 'Canlı yayınlar çekilemedi: $e');
    } finally {
      state = state.copyWith(isLiveSyncing: false);
    }

    // ==========================================
    // 2. FİLM (VOD) SENKRONİZASYONU
    // ==========================================
    try {
      state = state.copyWith(isMoviesSyncing: true);

      final vodCategories = allXtreamData['vod_categories'] is List 
          ? allXtreamData['vod_categories'] as List 
          : [];

      final vodStreams = await _apiClient.fetchVodStreams(
        serverUrl: url,
        username: username,
        password: password,
      );

      if (vodCategories.isNotEmpty && vodStreams.isNotEmpty) {
        final Map<String, int> counts = {};
        for (var vod in vodStreams) {
          final catId = vod['category_id']?.toString() ?? '';
          if (catId.isNotEmpty) {
            counts[catId] = (counts[catId] ?? 0) + 1;
          }
        }

        for (var cat in vodCategories) {
          if (cat is Map) {
            final catId = cat['category_id']?.toString() ?? '';
            cat['count'] = counts[catId] ?? 0;
          }
        }
      }

      if (vodCategories.isNotEmpty) {
        await DatabaseService.saveJsonData(profileIdStr, 'vod_categories', vodCategories);
      }

      if (vodStreams.isNotEmpty) {
        await DatabaseService.saveJsonData(profileIdStr, 'vod_streams', vodStreams);
        // Film tamamlandı -> Toplam kartına Canlı TV + Film eklendi
        state = state.copyWith(moviesCount: vodStreams.length);
      }
    } catch (e) {
      print('Film senkronizasyon hatası: $e');
      state = state.copyWith(error: 'Filmler çekilemedi: $e');
    } finally {
      state = state.copyWith(isMoviesSyncing: false);
    }

    // ==========================================
    // 3. DİZİ SENKRONİZASYONU
    // ==========================================
    try {
      state = state.copyWith(isSeriesSyncing: true);

      final seriesCategories = allXtreamData['series_categories'] is List 
          ? allXtreamData['series_categories'] as List 
          : [];

      final seriesList = await _apiClient.fetchSeries(
        serverUrl: url,
        username: username,
        password: password,
      );

      if (seriesCategories.isNotEmpty && seriesList.isNotEmpty) {
        final Map<String, int> counts = {};
        for (var series in seriesList) {
          final catId = series['category_id']?.toString() ?? '';
          if (catId.isNotEmpty) {
            counts[catId] = (counts[catId] ?? 0) + 1;
          }
        }

        for (var cat in seriesCategories) {
          if (cat is Map) {
            final catId = cat['category_id']?.toString() ?? '';
            cat['count'] = counts[catId] ?? 0;
          }
        }
      }

      if (seriesCategories.isNotEmpty) {
        await DatabaseService.saveJsonData(profileIdStr, 'series_categories', seriesCategories);
      }

      if (seriesList.isNotEmpty) {
        await DatabaseService.saveJsonData(profileIdStr, 'series_list', seriesList);
        // Dizi tamamlandı -> Toplam kartı tam nihai değere ulaştı
        state = state.copyWith(seriesCount: seriesList.length);
      }
    } catch (e) {
      print('Dizi senkronizasyon hatası: $e');
      state = state.copyWith(error: 'Diziler çekilemedi: $e');
    } finally {
      state = state.copyWith(isSeriesSyncing: false);
    }
  }
}