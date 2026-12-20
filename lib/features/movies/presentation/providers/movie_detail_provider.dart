import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/network/api_client.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';

final movieDetailProvider = FutureProvider.family.autoDispose<Map<String, dynamic>, Map<String, dynamic>>((ref, movie) async {
  // Eğer listeden gelen veride zaten detaylı 'info' objesi varsa tekrar istek atma
  if (movie['info'] is Map) {
    final info = movie['info'] as Map<String, dynamic>;
    if (info.containsKey('plot') || info.containsKey('description')) {
      return movie;
    }
  }

  try {
    final isar = DatabaseService.db;
    // Isar aktif profil sorgusu
    final activeProfile = await isar.profileModels
        .filter()
        .isActivatedEqualTo(true)
        .build()
        .findFirst();

    if (activeProfile == null) return movie;

    final apiClient = ApiClient();
    final url = activeProfile.url;
    final username = activeProfile.username ?? '';
    final password = activeProfile.password ?? '';

    final vodId = movie['stream_id'] ?? movie['vod_id'];
    final seriesId = movie['series_id'];

    Map<String, dynamic>? detailResult;

    if (vodId != null) {
      detailResult = await apiClient.fetchVodInfo(
        serverUrl: url,
        username: username,
        password: password,
        vodId: vodId,
      );
    } else if (seriesId != null) {
      detailResult = await apiClient.fetchSeriesInfo(
        serverUrl: url,
        username: username,
        password: password,
        seriesId: seriesId,
      );
    }

    if (detailResult != null) {
      return {...movie, ...detailResult};
    }
  } catch (e) {
    print('Detay çekme hatası: $e');
  }

  return movie;
});