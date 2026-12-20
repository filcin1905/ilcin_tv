// lib/core/providers/media_interaction_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/features/continue_watching/data/models/continue_watching_item_model.dart';

class MediaInteractionState {
  final bool isFavorite;
  final bool isDownloaded;
  final double watchProgress;
  final String? episodeInfo;

  const MediaInteractionState({
    this.isFavorite = false,
    this.isDownloaded = false,
    this.watchProgress = 0.0,
    this.episodeInfo,
  });

  MediaInteractionState copyWith({
    bool? isFavorite,
    bool? isDownloaded,
    double? watchProgress,
    String? episodeInfo,
  }) {
    return MediaInteractionState(
      isFavorite: isFavorite ?? this.isFavorite,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      watchProgress: watchProgress ?? this.watchProgress,
      episodeInfo: episodeInfo ?? this.episodeInfo,
    );
  }
}

class MediaInteractionNotifier extends AutoDisposeFamilyNotifier<MediaInteractionState, (String, MediaType)> {
  @override
  MediaInteractionState build((String, MediaType) arg) {
    final (mediaId, mediaType) = arg;
    Future.microtask(() => _loadFromActiveProfile(mediaId, mediaType));
    return const MediaInteractionState();
  }

  Future<void> _loadFromActiveProfile(String mediaId, MediaType mediaType) async {
    try {
      final isar = DatabaseService.db;
      final activeProfile = await isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .build()
          .findFirst();

      if (activeProfile != null) {
        bool isFav = false;
        bool isDl = false;
        double progress = 0.0;
        String? epInfo;

        switch (mediaType) {
          case MediaType.movie:
            isFav = activeProfile.favoriteMovieIds.contains(mediaId);
            isDl = activeProfile.downloadedMovieIds.contains(mediaId);
            final index = activeProfile.watchMovieIds.indexOf(mediaId);
            if (index != -1 && index < activeProfile.watchMovieProgressValues.length) {
              progress = activeProfile.watchMovieProgressValues[index];
            }
            break;

          case MediaType.series:
            isFav = activeProfile.favoriteSeriesIds.contains(mediaId);
            isDl = activeProfile.downloadedSeriesIds.contains(mediaId);

            // 1. ÖNCE BÖLÜM BAZLI KONTROL (Detay sayfasındaki spesifik bölüm kartı için)
            final episodeIndex = activeProfile.watchSeriesIds.indexOf(mediaId);
            if (episodeIndex != -1 && episodeIndex < activeProfile.watchSeriesProgressValues.length) {
              progress = activeProfile.watchSeriesProgressValues[episodeIndex];
            }

            // 2. EĞER BÖLÜM KAYDI BULUNAMDIYSA, ANA DİZİ (PARENT) KAYDNSINI KONTROL ET
            if (progress == 0.0) {
              final parentIndex = activeProfile.watchParentSeriesIds.indexOf(mediaId);
              if (parentIndex != -1 && parentIndex < activeProfile.watchParentSeriesProgressValues.length) {
                progress = activeProfile.watchParentSeriesProgressValues[parentIndex];
                if (parentIndex < activeProfile.watchParentSeriesEpisodeInfos.length) {
                  epInfo = activeProfile.watchParentSeriesEpisodeInfos[parentIndex];
                }
              }
            }
            break;

          case MediaType.live:
            isFav = activeProfile.favoriteLiveIds.contains(mediaId);
            isDl = false;
            progress = 0.0;
            break;
        }

        if (progress >= 0.95) {
          progress = 1.0;
        }

        state = MediaInteractionState(
          isFavorite: isFav,
          isDownloaded: isDl,
          watchProgress: progress,
          episodeInfo: epInfo,
        );
      }
    } catch (e) {
      print('Etkileşim yükleme hatası: $e');
    }
  }

  Future<void> toggleFavorite() async {
    final (mediaId, mediaType) = arg;
    try {
      final isar = DatabaseService.db;
      await isar.writeTxn(() async {
        final activeProfile = await isar.profileModels
            .filter()
            .isActivatedEqualTo(true)
            .build()
            .findFirst();

        if (activeProfile != null) {
          List<String> list;
          switch (mediaType) {
            case MediaType.movie:
              list = activeProfile.favoriteMovieIds.toList();
              break;
            case MediaType.series:
              list = activeProfile.favoriteSeriesIds.toList();
              break;
            case MediaType.live:
              list = activeProfile.favoriteLiveIds.toList();
              break;
          }

          if (list.contains(mediaId)) {
            list.remove(mediaId);
            state = state.copyWith(isFavorite: false);
          } else {
            list.add(mediaId);
            state = state.copyWith(isFavorite: true);
          }

          switch (mediaType) {
            case MediaType.movie:
              activeProfile.favoriteMovieIds = list;
              break;
            case MediaType.series:
              activeProfile.favoriteSeriesIds = list;
              break;
            case MediaType.live:
              activeProfile.favoriteLiveIds = list;
              break;
          }

          await isar.profileModels.put(activeProfile);
        }
      });
    } catch (e) {
      print('Favori kaydetme hatası: $e');
    }
  }

  Future<void> updateBadgeOnly({
    required String parentSeriesId,
    required int seasonNumber,
    required int episodeNumber,
  }) async {
    final (_, mediaType) = arg;
    if (mediaType != MediaType.series || parentSeriesId.isEmpty) return;

    try {
      final isar = DatabaseService.db;
      await isar.writeTxn(() async {
        final activeProfile = await isar.profileModels
            .filter()
            .isActivatedEqualTo(true)
            .build()
            .findFirst();

        if (activeProfile != null) {
          List<String> parentIds = activeProfile.watchParentSeriesIds.toList();
          List<double> parentValues = activeProfile.watchParentSeriesProgressValues.toList();
          List<String> parentInfos = activeProfile.watchParentSeriesEpisodeInfos.toList();

          while (parentValues.length < parentIds.length) {
            parentValues.add(0.0);
          }
          while (parentInfos.length < parentIds.length) {
            parentInfos.add('');
          }

          String epText = 'S$seasonNumber-B$episodeNumber';

          final pIndex = parentIds.indexOf(parentSeriesId);
          double existingProgress = 0.0;

          if (pIndex != -1) {
            existingProgress = parentValues[pIndex];
            parentIds.removeAt(pIndex);
            parentValues.removeAt(pIndex);
            parentInfos.removeAt(pIndex);
          }

          parentIds.insert(0, parentSeriesId);
          parentValues.insert(0, existingProgress);
          parentInfos.insert(0, epText);

          activeProfile.watchParentSeriesIds = parentIds;
          activeProfile.watchParentSeriesProgressValues = parentValues;
          activeProfile.watchParentSeriesEpisodeInfos = parentInfos;

          await isar.profileModels.put(activeProfile);
        }
      });

      state = state.copyWith(episodeInfo: 'S$seasonNumber-B$episodeNumber');
      ref.read(mediaInteractionProvider((parentSeriesId, MediaType.series)).notifier)
          ._loadFromActiveProfile(parentSeriesId, MediaType.series);

    } catch (e) {
      print('Rozet güncelleme hatası: $e');
    }
  }

  Future<void> updateProgress(
    double progress, {
    required String title,
    required String posterUrl,
    required String episodeId,
    String? localPosterPath,
    String? quality,
    String? duration,
    int? seasonNumber,
    int? episodeNumber,
    String? episodeInfo,
    String? parentSeriesId,
    int? lastPositionSeconds,
  }) async {
    final (rawMediaId, mediaType) = arg;
    if (mediaType == MediaType.live) return;

    final double finalProgress = progress >= 0.95 ? 1.0 : progress.clamp(0.0, 1.0);

    try {
      final isar = DatabaseService.db;
      
      final activeProfile = isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .build()
          .findFirstSync();

      if (activeProfile != null) {
        final profileId = activeProfile.id.toString();

        // A. ProfileModel Güncellemeleri (Bölüm ID listesi: watchSeriesIds)
        List<String> watchIds = mediaType == MediaType.movie
            ? activeProfile.watchMovieIds.toList()
            : activeProfile.watchSeriesIds.toList();
        List<double> watchValues = mediaType == MediaType.movie
            ? activeProfile.watchMovieProgressValues.toList()
            : activeProfile.watchSeriesProgressValues.toList();

        final String targetTrackId = mediaType == MediaType.series ? episodeId : rawMediaId;

        final index = watchIds.indexOf(targetTrackId);
        if (index != -1) {
          watchValues[index] = finalProgress;
        } else {
          watchIds.add(targetTrackId);
          watchValues.add(finalProgress);
        }

        // Eğer dizi ise ANA DİZİ (Parent) listelerini de güncelle
        if (mediaType == MediaType.series && parentSeriesId != null && parentSeriesId.isNotEmpty) {
          List<String> parentIds = activeProfile.watchParentSeriesIds.toList();
          List<double> parentValues = activeProfile.watchParentSeriesProgressValues.toList();
          List<String> parentInfos = activeProfile.watchParentSeriesEpisodeInfos.toList();

          while (parentValues.length < parentIds.length) {
            parentValues.add(0.0);
          }
          while (parentInfos.length < parentIds.length) {
            parentInfos.add('');
          }

          String epText = episodeInfo ?? '';
          if (epText.isEmpty && seasonNumber != null && episodeNumber != null) {
            epText = 'S$seasonNumber-B$episodeNumber';
          }

          final pIndex = parentIds.indexOf(parentSeriesId);
          if (pIndex != -1) {
            parentIds.removeAt(pIndex);
            parentValues.removeAt(pIndex);
            if (pIndex < parentInfos.length) parentInfos.removeAt(pIndex);
          }

          parentIds.insert(0, parentSeriesId);
          parentValues.insert(0, finalProgress);
          parentInfos.insert(0, epText);

          activeProfile.watchParentSeriesIds = parentIds;
          activeProfile.watchParentSeriesProgressValues = parentValues;
          activeProfile.watchParentSeriesEpisodeInfos = parentInfos;
        }

        if (mediaType == MediaType.movie) {
          activeProfile.watchMovieIds = watchIds;
          activeProfile.watchMovieProgressValues = watchValues;
        } else {
          activeProfile.watchSeriesIds = watchIds;
          activeProfile.watchSeriesProgressValues = watchValues;
        }

        // B. Veritabanına Yazma İşlemi ve watchedEpisodeIds Biriktirme
        await isar.writeTxn(() async {
          final String targetDbId = (mediaType == MediaType.series && parentSeriesId != null && parentSeriesId.isNotEmpty)
              ? parentSeriesId
              : rawMediaId;

          // Daha önce kaydedilmiş ContinueWatching kaydını ve izlenen bölümler listesini alıyoruz
          final existing = await isar.continueWatchingItemModels
              .filter()
              .mediaIdEqualTo(targetDbId)
              .build()
              .findFirst();

          List<String> accumulatedEpisodeIds = [];
          if (existing != null) {
            accumulatedEpisodeIds = existing.watchedEpisodeIds.toList();
          }

          // Eğer yeni bir bölüm izlendiyse ve listede yoksa ekle
          if (mediaType == MediaType.series && episodeId.isNotEmpty && !accumulatedEpisodeIds.contains(episodeId)) {
            accumulatedEpisodeIds.add(episodeId);
          }

          final watchItem = ContinueWatchingItemModel(
            mediaId: targetDbId,
            episodeId: mediaType == MediaType.series ? episodeId : null,
            profileId: profileId,
            title: title,
            posterUrl: posterUrl,
            localPosterPath: localPosterPath,
            mediaType: mediaType == MediaType.movie ? 'movie' : 'series',
            quality: quality,
            duration: duration,
            seasonNumber: seasonNumber,
            episodeNumber: episodeNumber,
            progress: finalProgress,
            lastPositionSeconds: lastPositionSeconds ?? 0,
            watchedEpisodeIds: accumulatedEpisodeIds, // <--- Geçmiş tüm bölümler burada saklanıyor!
            updatedAt: DateTime.now(),
          );
          
          if (existing != null) {
            watchItem.id = existing.id;
          }

          await isar.continueWatchingItemModels.put(watchItem);
          await isar.profileModels.put(activeProfile);
        });
      }

      state = state.copyWith(watchProgress: finalProgress);

      if (mediaType == MediaType.series && parentSeriesId != null && parentSeriesId.isNotEmpty) {
        ref.read(mediaInteractionProvider((parentSeriesId, MediaType.series)).notifier)
            ._loadFromActiveProfile(parentSeriesId, MediaType.series);
      }

    } catch (e) {
      print('İlerleme ve ContinueWatching kaydetme hatası: $e');
    }
  }
}

final mediaInteractionProvider = AutoDisposeNotifierProvider.family<MediaInteractionNotifier, MediaInteractionState, (String, MediaType)>(
  MediaInteractionNotifier.new,
);