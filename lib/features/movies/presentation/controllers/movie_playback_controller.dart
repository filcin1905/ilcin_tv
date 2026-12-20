// lib/features/movies/presentation/controllers/movie_playback_controller.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import 'package:ilcin_tv/features/downloads/data/models/download_item_model.dart';

class MoviePlaybackController {
  static Future<void> launchPlayer({
    required BuildContext context,
    required String mediaId,
    required String title,
    required String streamId,
    required MediaType mediaType,
    String? localPath,
    String containerExtension = 'mp4',
    Color accentColor = Colors.orange,
    required String posterUrl,
    String? localPosterPath,
    String? quality,
    String? duration,
    String? seriesId,
    int? seasonNumber,
    int? episodeNumber,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();

    try {
      final isar = DatabaseService.db;

      String? resolvedPath = localPath?.trim();
      if (resolvedPath == null || resolvedPath.isEmpty) {
        final downloadItem = await isar.downloadItemModels
            .filter()
            .mediaIdEqualTo(mediaId)
            .findFirst();

        if (downloadItem != null &&
            (downloadItem.isCompleted || downloadItem.progress >= 1.0)) {
          resolvedPath = downloadItem.localPath.trim();
        }
      }

      String videoUrl;

      if (resolvedPath != null && resolvedPath.isNotEmpty) {
        if (resolvedPath.startsWith('http://') ||
            resolvedPath.startsWith('https://') ||
            resolvedPath.startsWith('file://')) {
          videoUrl = resolvedPath;
        } else {
          videoUrl = Uri.file(resolvedPath).toString();
        }
      } else {
        if (streamId.trim().isEmpty) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Yayın akış kimliği (streamId) bulunamadı!')),
          );
          return;
        }

        final activeProfile = await isar.profileModels
            .filter()
            .isActivatedEqualTo(true)
            .findFirst();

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
        final cleanExt = containerExtension.trim().replaceFirst(RegExp(r'^\.+'), '');
        final ext = cleanExt.isNotEmpty ? cleanExt : 'mp4';

        videoUrl =
            '$formattedServerUrl/$endpoint/$username/$password/${streamId.trim()}.$ext';
      }

      if (context.mounted) {
        FocusManager.instance.primaryFocus?.unfocus();

        context.push(
          '/player',
          extra: <String, dynamic>{
            'videoUrl': videoUrl,
            'title': title,
            'mediaId': mediaId,
            'mediaType': mediaType,
            'accentColor': accentColor,
            'posterUrl': posterUrl,
            'localPosterPath': localPosterPath,
            'quality': quality,
            'duration': duration,
            'seriesId': seriesId,
            'seasonNumber': seasonNumber,
            'episodeNumber': episodeNumber,
          },
        );
      }
    } catch (e) {
      debugPrint('Oynatıcı başlatma hatası: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Oynatıcı başlatılamadı: $e')),
      );
    }
  }
}