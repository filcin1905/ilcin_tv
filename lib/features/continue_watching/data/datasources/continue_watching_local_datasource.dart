// lib/features/continue_watching/data/datasources/continue_watching_local_datasource.dart

import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import '../../../../core/storage/database_service.dart';
import '../../../../features/auth/data/models/profile_model.dart';
import '../models/continue_watching_item_model.dart';

class ContinueWatchingLocalDatasource {
  static Future<void> saveProgress(ContinueWatchingItemModel item) async {
    final isar = DatabaseService.db;
    item.updatedAt = DateTime.now();

    await isar.writeTxn(() async {
      final existingItem = await isar.continueWatchingItemModels
          .filter()
          .profileIdEqualTo(item.profileId)
          .mediaIdEqualTo(item.mediaId)
          .findFirst();

      if (existingItem != null) {
        item.id = existingItem.id;
        
        // Geçmişte izlenen bölümleri kaybetmemek için mevcut listeyi alıyoruz
        final existingEpisodes = existingItem.watchedEpisodeIds.toList();
        if (item.episodeId != null && item.episodeId!.isNotEmpty && !existingEpisodes.contains(item.episodeId)) {
          existingEpisodes.add(item.episodeId!);
        }
        item.watchedEpisodeIds = existingEpisodes;
      } else {
        if (item.episodeId != null && item.episodeId!.isNotEmpty) {
          item.watchedEpisodeIds = [item.episodeId!];
        } else {
          item.watchedEpisodeIds = [];
        }
      }

      await isar.continueWatchingItemModels.put(item);
    });
  }

  static Future<List<ContinueWatchingItemModel>> getContinueWatchingList(String profileId) async {
    final isar = DatabaseService.db;
    return await isar.continueWatchingItemModels
        .filter()
        .profileIdEqualTo(profileId)
        .sortByUpdatedAtDesc()
        .findAll();
  }

  static Future<ContinueWatchingItemModel?> getItem(String lookupId) async {
    final isar = DatabaseService.db;
    
    return await isar.continueWatchingItemModels
        .filter()
        .mediaIdEqualTo(lookupId)
        .or()
        .episodeIdEqualTo(lookupId)
        .findFirst();
  }

  static Stream<List<ContinueWatchingItemModel>> watchContinueWatchingList(String profileId) {
    final isar = DatabaseService.db;
    return isar.continueWatchingItemModels
        .filter()
        .profileIdEqualTo(profileId)
        .sortByUpdatedAtDesc()
        .watch(fireImmediately: true);
  }

  /// Diziyi ve o diziye ait geçmişte izlenmiş TÜM bölümleri kökten temizler
  static Future<void> removeItem(String mediaId) async {
    try {
      final isar = DatabaseService.db;

      await isar.writeTxn(() async {
        debugPrint('SİLİNMEK İSTENEN mediaId: $mediaId');

        // 1. Bu diziye ait ContinueWatching tablosundaki TÜM kayıtları çekiyoruz
        // (Buna hem ana dizi kaydı hem de o diziye ait alt bölümler dahildir)
        final relatedItems = await isar.continueWatchingItemModels
            .filter()
            .mediaIdEqualTo(mediaId)
            .or()
            .episodeIdEqualTo(mediaId)
            .findAll();

        final Set<String> episodeIdsToRemove = {};
        
        // Tablodan bulunan tüm episodeId'leri topluyoruz
        for (var item in relatedItems) {
          if (item.episodeId != null && item.episodeId!.isNotEmpty) {
            episodeIdsToRemove.add(item.episodeId!);
          }
          episodeIdsToRemove.addAll(item.watchedEpisodeIds);
        }

        // 2. Tablodan ilgili ana ve alt kayıtları tamamen sil
        await isar.continueWatchingItemModels
            .filter()
            .mediaIdEqualTo(mediaId)
            .deleteAll();

        await isar.continueWatchingItemModels
            .filter()
            .episodeIdEqualTo(mediaId)
            .deleteAll();

        // 3. Aktif profili al ve ProfileModel listelerinden temizle
        final activeProfile = await isar.profileModels
            .filter()
            .isActivatedEqualTo(true)
            .findFirst();

        if (activeProfile != null) {
          debugPrint('Önceki watchSeriesIds: ${activeProfile.watchSeriesIds}');
          debugPrint('Bulunan silinecek episodeId set\'i: $episodeIdsToRemove');

          List<String> sIds = activeProfile.watchSeriesIds.toList();
          List<double> sProg = activeProfile.watchSeriesProgressValues.toList();

          bool seriesListChanged = false;
          for (int i = sIds.length - 1; i >= 0; i--) {
            final currentId = sIds[i];
            
            // Eşleşme Koşulları:
            // 1. Doğrudan episodeIdsToRemove kümesinde geçiyorsa
            // 2. ID mediaId ile birebir eşleşiyorsa
            // 3. (Ekstra Güvence) Bölüm ID'si bu dizi ID'sini içeriyorsa veya ortak kalıptaysa
            if (episodeIdsToRemove.contains(currentId) || 
                currentId == mediaId || 
                currentId.contains(mediaId)) {
              sIds.removeAt(i);
              if (i < sProg.length) {
                sProg.removeAt(i);
              }
              seriesListChanged = true;
            }
          }

          if (seriesListChanged) {
            activeProfile.watchSeriesIds = sIds;
            activeProfile.watchSeriesProgressValues = sProg;
          }

          // Ana Dizi (Parent Series) listelerinden temizle
          final parentIdx = activeProfile.watchParentSeriesIds.indexOf(mediaId);
          if (parentIdx != -1) {
            final pIds = activeProfile.watchParentSeriesIds.toList()..removeAt(parentIdx);
            final pProg = activeProfile.watchParentSeriesProgressValues.toList();
            if (parentIdx < pProg.length) pProg.removeAt(parentIdx);

            final pInfos = activeProfile.watchParentSeriesEpisodeInfos.toList();
            if (parentIdx < pInfos.length) pInfos.removeAt(parentIdx);

            activeProfile.watchParentSeriesIds = pIds;
            activeProfile.watchParentSeriesProgressValues = pProg;
            activeProfile.watchParentSeriesEpisodeInfos = pInfos;
          }

          await isar.profileModels.put(activeProfile);
          debugPrint('Temizlik sonrası watchSeriesIds: ${activeProfile.watchSeriesIds}');
        }
      });
    } catch (e) {
      debugPrint('Kaldırma işlemi sırasında hata: $e');
    }
  }
}