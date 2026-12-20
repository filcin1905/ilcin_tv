// lib/features/downloads/presentation/widgets/download_progress_tile.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilcin_tv/core/constants/app_colors.dart';
import '../../data/models/download_item_model.dart';
import '../controllers/download_notifier.dart';

class DownloadProgressTile extends ConsumerWidget {
  final DownloadItemModel item;
  final Color accentColor;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const DownloadProgressTile({
    super.key,
    required this.item,
    this.accentColor = AppColors.downloadeds,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadState = ref.watch(downloadProvider(item.mediaId));
    final downloadNotifier = ref.read(downloadProvider(item.mediaId).notifier);

    final isDownloading = downloadState.isDownloading;
    final isCompleted = downloadState.isCompleted || item.isCompleted || item.progress >= 1.0;
    final progress = isCompleted ? 1.0 : (isDownloading ? downloadState.progress : item.progress);

    final mediaTypeColor = item.mediaType == 'series' ? AppColors.series : AppColors.movies;
    final displaySize = _getDisplayFileSize();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF131722),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              // 1. İlerleme Arka Plan Efekti
              if (isDownloading && progress > 0.0)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: progress.clamp(0.0, 1.0),
                      alignment: Alignment.centerLeft,
                      child: Container(
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.horizontal(
                            left: const Radius.circular(10),
                            right: progress >= 1.0 ? const Radius.circular(10) : Radius.zero,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // 2. Kartın İçeriği
              InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Row(
                    children: [
                      // Afiş Görseli
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: SizedBox(
                          width: 55,
                          height: 80,
                          child: _buildPosterWidget(),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Başlık, Rozetler ve Alt Bilgiyi Kusursuz Yerleştiren Kolon
                      Expanded(
                        child: SizedBox(
                          height: 80,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween, // Üste, ortaya ve alta eşit dağıtır
                            children: [
                              // 1. Satır: Title (Üst)
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              // 2. Satır: Rozetler (Orta)
                              Row(
                                children: [
                                  _buildBadge(
                                    item.mediaType == 'series' ? 'Dizi' : 'Film',
                                    mediaTypeColor,
                                    isSpecial: true,
                                  ),
                                  if (item.mediaType == 'series' && item.seasonNumber != null && item.episodeNumber != null) ...[
                                    const SizedBox(width: 6),
                                    _buildBadge('S${item.seasonNumber}-B${item.episodeNumber}', Colors.white70),
                                  ],
                                  if (item.quality != null && item.quality!.isNotEmpty) ...[
                                    const SizedBox(width: 6),
                                    _buildBadge(item.quality!, Colors.white70),
                                  ],
                                ],
                              ),

                              // 3. Satır: Süre ve GB Bilgisi (Alt)
                              Row(
                                children: [
                                  if (item.duration != null && item.duration!.isNotEmpty) ...[
                                    const Icon(Icons.access_time_rounded, size: 11.5, color: Colors.white60),
                                    const SizedBox(width: 3),
                                    Text(
                                      item.duration!,
                                      style: const TextStyle(color: Colors.white60, fontSize: 11.5, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                  if (item.duration != null && item.duration!.isNotEmpty && displaySize.isNotEmpty) ...[
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 5),
                                      child: Text('•', style: TextStyle(color: Colors.white38, fontSize: 11.5)),
                                    ),
                                  ],
                                  if (displaySize.isNotEmpty) ...[
                                    const Icon(Icons.sd_storage_rounded, size: 11.5, color: Colors.white60),
                                    const SizedBox(width: 3),
                                    Text(
                                      displaySize,
                                      style: const TextStyle(color: Colors.white60, fontSize: 11.5, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // 3. Sağ Taraf Aksiyonlar ve İndirme Yüzdesi
                      if (isDownloading)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '%${(progress * 100).toInt()}',
                              style: TextStyle(
                                color: accentColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 2),
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(8),
                              onPressed: () => _showConfirmDialog(
                                context,
                                title: 'İndirmeyi İptal Et',
                                content: 'Devam eden bu indirme iptal edilecek ve yarım kalan dosyalar temizlenecek. Emin misiniz?',
                                confirmText: 'İptal Et',
                                confirmColor: Colors.orangeAccent,
                                onConfirm: () => downloadNotifier.cancelDownload(),
                              ),
                              icon: const Icon(Icons.stop_rounded, color: Colors.orangeAccent, size: 20),
                              tooltip: 'İndirmeyi İptal Et',
                            ),
                          ],
                        )
                      else
                        IconButton(
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(8),
                          onPressed: () => _showConfirmDialog(
                            context,
                            title: 'İndirmeyi Sil',
                            content: 'Bu içerik cihazınızdan kalıcı olarak silinecek. Emin misiniz?',
                            confirmText: 'Sil',
                            confirmColor: Colors.redAccent,
                            onConfirm: onDelete,
                          ),
                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                          tooltip: 'İndirmeyi Sil',
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDisplayFileSize() {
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

  void _showConfirmDialog(
    BuildContext context, {
    required String title,
    required String content,
    required String confirmText,
    required Color confirmColor,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1D212C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF2C3141), width: 1),
        ),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Text(
          content,
          style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: Text(
              confirmText,
              style: TextStyle(color: confirmColor, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPosterWidget() {
    if (item.localPosterPath != null &&
        item.localPosterPath!.isNotEmpty &&
        File(item.localPosterPath!).existsSync()) {
      return Image.file(
        File(item.localPosterPath!),
        fit: BoxFit.cover,
      );
    } else if (item.posterUrl.isNotEmpty) {
      return Image.network(
        item.posterUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFF1D212C),
      child: const Icon(Icons.movie_rounded, color: Colors.white24, size: 22),
    );
  }

  Widget _buildBadge(String text, Color color, {bool isSpecial = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: isSpecial ? color.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isSpecial ? color : Colors.white70,
          fontSize: 11.5,
          fontWeight: isSpecial ? FontWeight.bold : FontWeight.w600,
        ),
      ),
    );
  }
}