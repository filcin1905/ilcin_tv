// lib/features/series/presentation/controllers/series_playback_controller.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';

class SeriesPlaybackController {
  static Future<void> launchPlayer({
    required BuildContext context,
    required String episodeId,
    required String seriesId,
    int? seasonNumber,
    int? episodeNumber,
    required String title,
    required String streamId,
    required MediaType mediaType,
    String containerExtension = 'mp4',
    required Color accentColor,
    required String posterUrl,
    String? localPosterPath,
    String? quality,
    String? duration,
    Map<String, dynamic>? seriesData,
    String? directVideoUrl,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();

    try {
      String resolvedVideoUrl = (directVideoUrl ?? '').trim();

      if (resolvedVideoUrl.isEmpty) {
        if (streamId.trim().isEmpty) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Yayın akış kimliği (streamId) bulunamadı!')),
          );
          return;
        }

        final isar = DatabaseService.db;
        final profiles = await isar.profileModels
            .filter()
            .isActivatedEqualTo(true)
            .findAll();

        final activeProfile = profiles.isNotEmpty ? profiles.first : null;

        if (!context.mounted) return;

        if (activeProfile == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Aktif profil bulunamadı!')),
          );
          return;
        }

        final serverUrl = activeProfile.url.trim();
        final username = (activeProfile.username ?? '').trim();
        final password = (activeProfile.password ?? '').trim();

        if (serverUrl.isEmpty || username.isEmpty || password.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sunucu bağlantı bilgileri eksik!')),
          );
          return;
        }

        final formattedServerUrl = serverUrl.endsWith('/')
            ? serverUrl.substring(0, serverUrl.length - 1)
            : serverUrl;

        final endpoint = mediaType == MediaType.series ? 'series' : 'movie';
        final ext = containerExtension.trim().isNotEmpty
            ? containerExtension.trim().replaceFirst(RegExp(r'^\.+'), '')
            : 'mp4';

        resolvedVideoUrl =
            '$formattedServerUrl/$endpoint/$username/$password/${streamId.trim()}.$ext';
      }

      if (!context.mounted) return;

      FocusManager.instance.primaryFocus?.unfocus();

      context.push(
        '/player',
        extra: <String, dynamic>{
          'videoUrl': resolvedVideoUrl,
          'title': title,
          'mediaId': episodeId,
          'seriesId': seriesId,
          'seasonNumber': seasonNumber,
          'episodeNumber': episodeNumber,
          'mediaType': mediaType,
          'accentColor': accentColor,
          'posterUrl': posterUrl,
          'localPosterPath': localPosterPath,
          'quality': quality,
          'duration': duration,
          'seriesData': seriesData,
        },
      );
    } catch (e) {
      debugPrint('Dizi oynatıcı başlatma hatası: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Oynatıcı başlatılamadı: $e')),
      );
    }
  }
}