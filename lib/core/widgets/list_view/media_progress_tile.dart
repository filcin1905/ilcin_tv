// lib/core/widgets/list_view/media_progress_tile.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/constants/app_colors.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class MediaProgressTile extends StatelessWidget {
  final String title;
  final String posterUrl;
  final String? localPosterPath;
  final String mediaType; // 'movie' veya 'series'
  final String? quality;
  final String? duration;
  final String? secondaryInfo; 
  final int? seasonNumber;
  final int? episodeNumber;
  
  final double progress; 
  final bool isCompleted;
  final bool isProgressActive; 
  final Color accentColor;

  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? customStatusText; 
  final Widget? customTrailing; // Sağ tarafı tamamen özelleştirmek için (Örn: İndiriliyor şık kutusu)

  // Çoklu Seçim Modu Parametreleri
  final bool isSelected;
  final bool isSelectionMode;
  final ValueChanged<bool?>? onSelectionChanged;

  const MediaProgressTile({
    super.key,
    required this.title,
    required this.posterUrl,
    this.localPosterPath,
    required this.mediaType,
    this.quality,
    this.duration,
    this.secondaryInfo,
    this.seasonNumber,
    this.episodeNumber,
    required this.progress,
    this.isCompleted = false,
    this.isProgressActive = false,
    required this.accentColor,
    required this.onTap,
    this.onLongPress,
    this.customStatusText,
    this.customTrailing,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    final mediaTypeColor = mediaType == 'series' ? AppColors.series : AppColors.movies;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: AppFocusBorder(
        onTap: onTap,
        activeColor: accentColor,
        borderRadius: 10,
        isSelected: false, // AppFocusBorder'ın kendi seçim çerçevesini devre dışı bırakıyoruz
        enableScale: false,
        padding: EdgeInsets.zero,
        builder: (context, isFocused) {
          if (isFocused) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                Scrollable.ensureVisible(
                  context,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  alignment: 0.5,
                  alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
                );
              }
            });
          }

          return GestureDetector(
            onLongPress: onLongPress,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                color: const Color(0xFF131722), // Sabit arka plan, seçimde renk değişmez
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.05), // Sabit ince border
                  width: 1.0,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  children: [
                    // 1. Arka Plan İlerleme Efekti
                    if (isProgressActive && progress > 0.0)
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress.clamp(0.0, 1.0),
                            alignment: Alignment.centerLeft,
                            child: Container(
                              decoration: BoxDecoration(
                                color: accentColor.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.horizontal(
                                  left: const Radius.circular(10),
                                  right: progress >= 1.0 ? const Radius.circular(10) : Radius.zero,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // 2. Kart İçeriği
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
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

                          // Başlık, Rozetler ve Alt Bilgi Kolonu
                          Expanded(
                            child: SizedBox(
                              height: 80,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // 1. Satır: Title
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  // 2. Satır: Rozetler
                                  Row(
                                    children: [
                                      _buildBadge(
                                        mediaType == 'series' ? 'Dizi' : 'Film',
                                        mediaTypeColor,
                                        isSpecial: true,
                                      ),
                                      if (mediaType == 'series' && seasonNumber != null && episodeNumber != null) ...[
                                        const SizedBox(width: 6),
                                        _buildBadge('S$seasonNumber-B$episodeNumber', Colors.white70),
                                      ],
                                      if (quality != null && quality!.isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        _buildBadge(quality!, Colors.white70),
                                      ],
                                    ],
                                  ),

                                  // 3. Satır: Süre ve İkincil Bilgi
                                  Row(
                                    children: [
                                      if (duration != null && duration!.isNotEmpty) ...[
                                        const Icon(Icons.access_time_rounded, size: 11.5, color: Colors.white60),
                                        const SizedBox(width: 3),
                                        Text(
                                          duration!,
                                          style: const TextStyle(color: Colors.white60, fontSize: 11.5, fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                      if (duration != null && duration!.isNotEmpty && secondaryInfo != null && secondaryInfo!.isNotEmpty) ...[
                                        const Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 5),
                                          child: Text('•', style: TextStyle(color: Colors.white38, fontSize: 11.5)),
                                        ),
                                      ],
                                      if (secondaryInfo != null && secondaryInfo!.isNotEmpty) ...[
                                        const Icon(Icons.sd_storage_rounded, size: 11.5, color: Colors.white60),
                                        const SizedBox(width: 3),
                                        Text(
                                          secondaryInfo!,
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

                          // 3. Sağ Taraf: Seçim Modunda Checkbox, Normalde customTrailing gösterilir
                          if (isSelectionMode) ...[
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: InkWell(
                                onTap: () {
                                  if (onSelectionChanged != null) {
                                    onSelectionChanged!(!isSelected);
                                  }
                                },
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isSelected ? accentColor : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: isSelected ? accentColor : Colors.white38,
                                      width: 2,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                                      : null,
                                ),
                              ),
                            ),
                          ] else if (customTrailing != null) ...[
                            customTrailing!,
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPosterWidget() {
    final trimmedLocalPath = localPosterPath?.trim();
    final trimmedPosterUrl = posterUrl.trim();

    if (trimmedLocalPath != null &&
        trimmedLocalPath.isNotEmpty &&
        File(trimmedLocalPath).existsSync()) {
      return Image.file(
        File(trimmedLocalPath),
        fit: BoxFit.cover,
      );
    } else if (trimmedPosterUrl.isNotEmpty) {
      return Image.network(
        trimmedPosterUrl,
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
        color: isSpecial ? color.withValues(alpha: 0.99) : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}