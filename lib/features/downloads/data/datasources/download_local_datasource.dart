// lib/features/downloads/data/datasources/download_local_datasource.dart

import 'dart:io';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import 'package:isar/isar.dart';
import '../models/download_item_model.dart';

class DownloadLocalDatasource {
  /// İndirme kaydını oluşturur ve ilgili ProfileModel listesine (movie/series) ID'yi ekler
  static Future<void> saveDownload(DownloadItemModel item) async {
    final isar = DatabaseService.db;
    
    await isar.writeTxn(() async {
      // 1. DownloadItemModel tablosuna kaydet
      await isar.downloadItemModels.putByMediaId(item);

      // 2. İlgili profili bulup downloaded listesini güncelle
      final profile = await isar.profileModels.get(int.tryParse(item.profileId) ?? 0) 
          ?? await isar.profileModels.filter().isActivatedEqualTo(true).findFirst();

      if (profile != null) {
        if (item.mediaType == 'movie') {
          List<String> mIds = profile.downloadedMovieIds.toList();
          if (!mIds.contains(item.mediaId)) {
            mIds.add(item.mediaId);
            profile.downloadedMovieIds = mIds;
          }
        } else {
          List<String> sIds = profile.downloadedSeriesIds.toList();
          if (!sIds.contains(item.mediaId)) {
            sIds.add(item.mediaId);
            profile.downloadedSeriesIds = sIds;
          }
        }
        await isar.profileModels.put(profile);
      }
    });
  }

  static Future<DownloadItemModel?> getDownload(String mediaId) async {
    final isar = DatabaseService.db;
    return await isar.downloadItemModels
        .filter()
        .mediaIdEqualTo(mediaId)
        .findFirst();
  }

  static Future<List<DownloadItemModel>> getAllDownloads(String profileId) async {
    final isar = DatabaseService.db;
    return await isar.downloadItemModels
        .filter()
        .profileIdEqualTo(profileId)
        .findAll();
  }

  /// Fiziksel dosyaları siler, Isar tablosundan kaydı kaldırır ve ProfileModel listelerinden temizler
  static Future<void> deleteDownload(String mediaId) async {
    final isar = DatabaseService.db;
    final item = await getDownload(mediaId);
    
    if (item != null) {
      try {
        if (item.localPath.isNotEmpty) {
          final videoFile = File(item.localPath);
          if (await videoFile.exists()) {
            await videoFile.delete();
          }
        }
        if (item.localPosterPath != null && item.localPosterPath!.isNotEmpty) {
          final posterFile = File(item.localPosterPath!);
          if (await posterFile.exists()) {
            await posterFile.delete();
          }
        }
      } catch (e) {
        print('Dosya silme hatası: $e');
      }

      await isar.writeTxn(() async {
        // 1. DownloadItemModel tablosundan sil
        await isar.downloadItemModels.filter().mediaIdEqualTo(mediaId).deleteAll();

        // 2. Aktif profilden veya item'ın profilinden downloaded ID'sini kaldır
        final profile = await isar.profileModels.get(int.tryParse(item.profileId) ?? 0) 
            ?? await isar.profileModels.filter().isActivatedEqualTo(true).findFirst();

        if (profile != null) {
          if (item.mediaType == 'movie') {
            List<String> mIds = profile.downloadedMovieIds.toList();
            if (mIds.remove(mediaId)) {
              profile.downloadedMovieIds = mIds;
            }
          } else {
            List<String> sIds = profile.downloadedSeriesIds.toList();
            if (sIds.remove(mediaId)) {
              profile.downloadedSeriesIds = sIds;
            }
          }
          await isar.profileModels.put(profile);
        }
      });
    }
  }
}