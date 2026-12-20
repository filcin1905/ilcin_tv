// lib/features/downloads/presentation/screens/downloads_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import 'package:ilcin_tv/core/constants/app_colors.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/providers/active_profile_provider.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/features/movies/presentation/controllers/movie_playback_controller.dart';
import 'package:ilcin_tv/core/utils/storage_helper.dart';
import 'package:ilcin_tv/core/utils/app_dialogs.dart';

import '../../data/models/download_item_model.dart';
import '../../data/datasources/download_local_datasource.dart';
import '../controllers/download_notifier.dart';
import 'package:ilcin_tv/core/widgets/list_view/media_progress_tile.dart';
import 'package:ilcin_tv/core/widgets/list_view/section_header.dart';
import 'package:ilcin_tv/core/widgets/list_view/section_sidebar.dart';

final downloadFilterProvider = StateProvider.autoDispose<String>((ref) => 'Tümü');

// Seçim modu ve seçilen öğe ID'leri
final downloadSelectionModeProvider = StateProvider.autoDispose<bool>((ref) => false);
final downloadSelectedIdsProvider = StateProvider.autoDispose<Set<String>>((ref) => {});

final downloadsListProvider = StreamProvider.autoDispose<List<DownloadItemModel>>((ref) {
  final activeProfile = ref.watch(activeProfileStreamProvider).value;
  final profileId = activeProfile?.id.toString() ?? 'default';

  final isar = DatabaseService.db;
  return isar.downloadItemModels
      .filter()
      .profileIdEqualTo(profileId)
      .watch(fireImmediately: true);
});

class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  String _getDisplayFileSize(DownloadItemModel item) {
    if (item.fileSize != null && item.fileSize!.isNotEmpty) {
      return item.fileSize!;
    }
    if (item.localPath.isNotEmpty) {
      final file = File(item.localPath);
      if (file.existsSync()) {
        try {
          final bytes = file.lengthSync();
          final mb = bytes / (1024 * 1024);
          if (mb >= 1024) {
            return '${(mb / 1024).toStringAsFixed(1)} GB';
          } else {
            return '${mb.toStringAsFixed(1)} MB';
          }
        } catch (_) {}
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadsAsync = ref.watch(downloadsListProvider);
    final selectedFilter = ref.watch(downloadFilterProvider);
    final isSelectionMode = ref.watch(downloadSelectionModeProvider);
    final selectedIds = ref.watch(downloadSelectedIdsProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.background,
      body: SafeArea(
        left: false,
        right: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: downloadsAsync.when(
            data: (downloads) {
              final totalCount = downloads.length;
              final movieCount = downloads.where((i) => i.mediaType == 'movie').length;
              final seriesCount = downloads.where((i) => i.mediaType == 'series').length;

              final filteredList = downloads.where((item) {
                if (selectedFilter == 'Filmler') return item.mediaType == 'movie';
                if (selectedFilter == 'Diziler') return item.mediaType == 'series';
                return true;
              }).toList();

              return FutureBuilder<List<double>>(
                future: Future.wait([
                  StorageHelper.calculateAppUsedStorage(downloads),
                  StorageHelper.getTotalDeviceStorage(),
                  StorageHelper.getFreeDeviceStorage(),
                ]),
                builder: (context, snapshot) {
                  final storageData = snapshot.data ?? [0.0, 128.0, 32.0];
                  final appUsedGb = storageData[0];
                  final totalDeviceGb = storageData[1];
                  final freeDeviceGb = storageData[2];

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. SOL BÜTÜNLEŞİK PANEL (Sidebar ve Kapasite Kartı)
                      SectionSidebar(
                        title: 'İNDİRİLENLER',
                        selectedFilter: selectedFilter,
                        accentColor: AppColors.downloadeds,
                        showStorageCard: true,
                        totalStorageGb: totalDeviceGb,
                        freeStorageGb: freeDeviceGb,
                        appUsedGb: appUsedGb,
                        onFilterChanged: (filter) {
                          ref.read(downloadFilterProvider.notifier).state = filter;
                          // Filtre değiştiğinde seçimi sıfırla
                          ref.read(downloadSelectionModeProvider.notifier).state = false;
                          ref.read(downloadSelectedIdsProvider.notifier).state = {};
                        },
                        onBackPressed: () => Navigator.of(context).pop(),
                        totalCount: totalCount,
                        movieCount: movieCount,
                        seriesCount: seriesCount,
                      ),
                      const SizedBox(width: 10),

                      // 2. SAĞ TARAF (Ortak SectionHeader + İndirme Listesi)
                      Expanded(
                        child: Column(
                          children: [
                            SectionHeader(
                              title: selectedFilter,
                              accentColor: AppColors.downloadeds,
                              isSelectionMode: isSelectionMode,
                              selectedCount: selectedIds.length,
                              onToggleSelectionMode: () {
                                final currentMode = ref.read(downloadSelectionModeProvider);
                                ref.read(downloadSelectionModeProvider.notifier).state = !currentMode;
                                ref.read(downloadSelectedIdsProvider.notifier).state = {};
                              },
                              onBatchActionPressed: () {
                                if (selectedIds.isEmpty) return;
                                AppDialogs.showConfirmDialog(
                                  context,
                                  title: 'Seçilenleri Sil',
                                  content: '${selectedIds.length} öğe cihazınızdan ve veritabanından silinecek. Emin misiniz?',
                                  confirmText: 'Sil',
                                  confirmColor: Colors.redAccent,
                                  onConfirm: () async {
                                    for (var id in selectedIds) {
                                      await DownloadLocalDatasource.deleteDownload(id);
                                    }
                                    ref.read(downloadSelectionModeProvider.notifier).state = false;
                                    ref.read(downloadSelectedIdsProvider.notifier).state = {};
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Seçilen indirmeler başarıyla silindi.')),
                                      );
                                    }
                                  },
                                );
                              },
                              onMenuSelected: (value) {
                                if (value == 'clear_all_downloads') {
                                  AppDialogs.showConfirmDialog(
                                    context,
                                    title: 'Tümünü Sil',
                                    content: 'İndirilen tüm içerikler ve dosyalar silinecek. Emin misiniz?',
                                    confirmText: 'Tümünü Sil',
                                    confirmColor: Colors.redAccent,
                                    onConfirm: () async {
                                      final itemsToDelete = downloads.where((item) {
                                        if (selectedFilter == 'Filmler') return item.mediaType == 'movie';
                                        if (selectedFilter == 'Diziler') return item.mediaType == 'series';
                                        return true;
                                      }).toList();

                                      for (var item in itemsToDelete) {
                                        await DownloadLocalDatasource.deleteDownload(item.mediaId);
                                      }

                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('$selectedFilter kategorisindeki tüm indirmeler temizlendi.')),
                                        );
                                      }
                                    },
                                  );
                                }
                              },
                              menuItems: [
                                const PopupMenuItem<String>(
                                  value: 'clear_all_downloads',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_sweep_rounded, color: Colors.redAccent, size: 16),
                                      SizedBox(width: 8),
                                      Text('Tümünü Sil', style: TextStyle(color: Colors.white, fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: filteredList.isEmpty
                                  ? const Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.folder_open_rounded, size: 56, color: Colors.white24),
                                          SizedBox(height: 12),
                                          Text(
                                            'Bu kategoride indirilen içerik bulunamadı',
                                            style: TextStyle(color: Colors.white54, fontSize: 14),
                                          ),
                                        ],
                                      ),
                                    )
                                  : ListView.separated(
                                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                                      itemCount: filteredList.length,
                                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                                      itemBuilder: (context, index) {
                                        final item = filteredList[index];
                                        
                                        final downloadState = ref.watch(downloadProvider(item.mediaId));
                                        final downloadNotifier = ref.read(downloadProvider(item.mediaId).notifier);

                                        final isDownloading = downloadState.isDownloading;
                                        final isCompleted = downloadState.isCompleted || item.isCompleted || item.progress >= 1.0;
                                        final progress = isCompleted ? 1.0 : (isDownloading ? downloadState.progress : item.progress);
                                        final displaySize = _getDisplayFileSize(item);
                                        final isSelected = selectedIds.contains(item.mediaId);

                                        return MediaProgressTile(
                                          title: item.title,
                                          posterUrl: item.posterUrl,
                                          localPosterPath: item.localPosterPath,
                                          mediaType: item.mediaType,
                                          quality: item.quality,
                                          duration: item.duration,
                                          secondaryInfo: displaySize.isNotEmpty ? displaySize : null,
                                          seasonNumber: item.seasonNumber,
                                          episodeNumber: item.episodeNumber,
                                          progress: progress,
                                          isCompleted: isCompleted,
                                          isProgressActive: isDownloading,
                                          accentColor: AppColors.downloadeds,
                                          isSelectionMode: isSelectionMode,
                                          isSelected: isSelected,
                                          onSelectionChanged: (selected) {
                                            final currentSet = Set<String>.from(ref.read(downloadSelectedIdsProvider));
                                            if (selected == true) {
                                              currentSet.add(item.mediaId);
                                            } else {
                                              currentSet.remove(item.mediaId);
                                            }
                                            ref.read(downloadSelectedIdsProvider.notifier).state = currentSet;
                                          },
                                          onLongPress: () {
                                            if (!isSelectionMode) {
                                              ref.read(downloadSelectionModeProvider.notifier).state = true;
                                              ref.read(downloadSelectedIdsProvider.notifier).state = {item.mediaId};
                                            }
                                          },
                                          onTap: () {
                                            if (isSelectionMode) {
                                              final currentSet = Set<String>.from(ref.read(downloadSelectedIdsProvider));
                                              if (currentSet.contains(item.mediaId)) {
                                                currentSet.remove(item.mediaId);
                                              } else {
                                                currentSet.add(item.mediaId);
                                              }
                                              ref.read(downloadSelectedIdsProvider.notifier).state = currentSet;
                                            } else {
                                              if (progress >= 1.0 || isCompleted) {
                                                if (item.localPath.isNotEmpty) {
                                                  final mediaTypeEnum = item.mediaType == 'series'
                                                      ? MediaType.series
                                                      : MediaType.movie;

                                                  MoviePlaybackController.launchPlayer(
                                                    context: context,
                                                    mediaId: item.mediaId,
                                                    title: item.title,
                                                    streamId: item.mediaId,
                                                    mediaType: mediaTypeEnum,
                                                    localPath: item.localPath,
                                                    posterUrl: item.posterUrl,          
                                                    localPosterPath: item.localPosterPath,   
                                                    quality: item.quality,                 
                                                    duration: item.duration,                     
                                                  );
                                                }
                                              } else {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text('İçerik henüz tamamen indirilmedi!')),
                                                );
                                              }
                                            }
                                          },
                                          customTrailing: isDownloading
                                              ? Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                  decoration: BoxDecoration(
                                                    color: Colors.redAccent.withValues(alpha: 0.1),
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(
                                                      color: Colors.redAccent.withValues(alpha: 0.25),
                                                      width: 1,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        'İndiriliyor • %${(progress * 100).toInt()}',
                                                        style: const TextStyle(
                                                          color: Colors.redAccent,
                                                          fontSize: 11.5,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      InkWell(
                                                        onTap: () => AppDialogs.showConfirmDialog(
                                                          context,
                                                          title: 'İndirmeyi İptal Et',
                                                          content: 'Devam eden bu indirme iptal edilecek ve yarım kalan dosyalar temizlenecek. Emin misiniz?',
                                                          confirmText: 'İptal Et',
                                                          confirmColor: Colors.redAccent,
                                                          onConfirm: () => downloadNotifier.cancelDownload(),
                                                        ),
                                                        borderRadius: BorderRadius.circular(4),
                                                        child: const Padding(
                                                          padding: EdgeInsets.all(2),
                                                          child: Icon(
                                                            Icons.close_rounded,
                                                            color: Colors.redAccent,
                                                            size: 18,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                )
                                              : null,
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.downloadeds),
            ),
            error: (error, stack) => Center(
              child: Text(
                'Hata: $error',
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ),
        ),
      ),
    );
  }
}