// lib/features/downloads/presentation/controllers/download_notifier.dart

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import '../../data/datasources/download_local_datasource.dart';
import '../../data/models/download_item_model.dart';

class DownloadState {
  final bool isDownloading;
  final bool isCompleted;
  final double progress;

  const DownloadState({
    this.isDownloading = false,
    this.isCompleted = false,
    this.progress = 0.0,
  });

  DownloadState copyWith({
    bool? isDownloading,
    bool? isCompleted,
    double? progress,
  }) {
    return DownloadState(
      isDownloading: isDownloading ?? this.isDownloading,
      isCompleted: isCompleted ?? this.isCompleted,
      progress: progress ?? this.progress,
    );
  }
}

final downloadProvider = StateNotifierProvider.family<DownloadNotifier, DownloadState, String>(
  (ref, mediaId) => DownloadNotifier(mediaId),
);

class DownloadNotifier extends StateNotifier<DownloadState> {
  final String mediaId;
  late final Dio _dio;
  CancelToken? _cancelToken;

  DownloadNotifier(this.mediaId) : super(const DownloadState()) {
    _dio = Dio(BaseOptions(
      headers: {
        'User-Agent': 'VLC/3.0.16 LibVLC/3.0.16',
      },
    ));
    _checkInitialStatus();
  }

  Future<void> _checkInitialStatus() async {
    final existing = await DownloadLocalDatasource.getDownload(mediaId);
    if (existing != null) {
      if (existing.isCompleted || existing.progress >= 1.0) {
        state = state.copyWith(isCompleted: true, progress: 1.0);
      } else if (existing.progress > 0.0) {
        state = state.copyWith(progress: existing.progress);
      }
    }
  }

  /// İndirmeyi iptal eder, ağ bağlantısını keser ve veritabanından/dosyadan temizler
  Future<void> cancelDownload() async {
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel('Kullanıcı tarafından iptal edildi');
    }

    await DownloadLocalDatasource.deleteDownload(mediaId);
    state = const DownloadState(isDownloading: false, isCompleted: false, progress: 0.0);
    debugPrint('>>> İndirme iptal edildi ve temizlendi: $mediaId');
  }

  Future<void> startDownload({
    required String mediaId,
    required String streamId,
    required String title,
    required String posterUrl,
    required String profileId,
    required MediaType mediaType,
    required String serverUrl,
    required String username,
    required String password,
    String containerExtension = 'mp4',
    String? duration,
    String? quality,
    String? fileSize,
    int? seasonNumber,
    int? episodeNumber,
    String? episodeTitle,
  }) async {
    if (state.isDownloading || state.isCompleted) return;

    try {
      if (serverUrl.isEmpty) {
        debugPrint('>>> İndirme Hatası: Sunucu URL boş!');
        return;
      }

      final formattedServerUrl = serverUrl.endsWith('/') 
          ? serverUrl.substring(0, serverUrl.length - 1) 
          : serverUrl;
          
      final endpoint = mediaType == MediaType.series ? 'series' : 'movie';
      final ext = containerExtension.isNotEmpty ? containerExtension : 'mp4';
      final url = '$formattedServerUrl/$endpoint/$username/$password/$streamId.$ext';

      debugPrint('>>> İNDİRME BAŞLATILIYOR URL: $url');

      final dir = await getApplicationDocumentsDirectory();
      final savePath = '${dir.path}/$mediaId.$ext';
      
      final posterSavePath = '${dir.path}/poster_$mediaId.jpg';
      String? downloadedPosterPath;

      _cancelToken = CancelToken();

      if (posterUrl.isNotEmpty) {
        try {
          await _dio.download(posterUrl, posterSavePath, cancelToken: _cancelToken);
          downloadedPosterPath = posterSavePath;
        } catch (e) {
          if (e is DioException && CancelToken.isCancel(e)) return;
          debugPrint('Poster indirme hatası (Önemsiz): $e');
        }
      }

      final initialItem = DownloadItemModel()
        ..mediaId = mediaId
        ..profileId = profileId
        ..title = title
        ..posterUrl = posterUrl
        ..localPath = savePath
        ..localPosterPath = downloadedPosterPath
        ..mediaType = mediaType == MediaType.series ? 'series' : 'movie'
        ..duration = duration
        ..quality = quality
        ..fileSize = fileSize
        ..seasonNumber = seasonNumber
        ..episodeNumber = episodeNumber
        ..episodeTitle = episodeTitle
        ..progress = 0.0
        ..isCompleted = false;

      await DownloadLocalDatasource.saveDownload(initialItem);
      state = state.copyWith(isDownloading: true, progress: 0.0);

      // Video İndirme İşlemi
      await _dio.download(
        url,
        savePath,
        cancelToken: _cancelToken,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = received / total;
            state = state.copyWith(progress: progress);

            initialItem.progress = progress;
            DownloadLocalDatasource.saveDownload(initialItem);
          }
        },
      );

      // İNDİRME TAMAMLANDIĞINDA GERÇEK DOSYA BOYUTUNU HESAPLA
      final file = File(savePath);
      if (file.existsSync()) {
        final bytes = await file.length();
        final mb = bytes / (1024 * 1024);
        initialItem.fileSize = mb >= 1024 
            ? '${(mb / 1024).toStringAsFixed(1)} GB' 
            : '${mb.toStringAsFixed(1)} MB';
      }

      initialItem.progress = 1.0;
      initialItem.isCompleted = true;
      initialItem.downloadedAt = DateTime.now();
      await DownloadLocalDatasource.saveDownload(initialItem);

      state = state.copyWith(isDownloading: false, isCompleted: true, progress: 1.0);
    } catch (e, stackTrace) {
      if (e is DioException && CancelToken.isCancel(e)) {
        debugPrint('>>> İndirme kullanıcı tarafından iptal edildi.');
        return;
      }

      debugPrint('>>> İNDİRME HATASI DETAYI: $e');
      debugPrint('>>> STACKTRACE: $stackTrace');
      
      if (e is DioException) {
        debugPrint('>>> Dio Hata Yanıtı: ${e.response?.statusCode} ${e.response?.data}');
      }

      state = state.copyWith(isDownloading: false, progress: 0.0);
    }
  }
}