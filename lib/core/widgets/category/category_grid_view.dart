import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/core/providers/media_interaction_provider.dart';

import '../app_focus_border.dart';
import '../common/cached_poster_image.dart';

class CategoryGridView extends StatelessWidget {
  final List<dynamic> items;
  final Color accentColor;
  final String emptyMessage;
  final Function(dynamic item) onItemTap;
  final Function(dynamic item)? onItemLongPress;
  final double? childAspectRatio;
  final bool showTitles;
  final bool showProgress;

  // Çoklu Seçim Parametreleri
  final bool isSelectionMode;
  final Set<String> selectedIds;
  final Function(String itemId, bool isSelected)? onItemSelectionChanged;

  const CategoryGridView({
    super.key,
    required this.items,
    required this.accentColor,
    required this.emptyMessage,
    required this.onItemTap,
    this.onItemLongPress,
    this.childAspectRatio,
    this.showTitles = true,
    this.showProgress = false,
    this.isSelectionMode = false,
    this.selectedIds = const {},
    this.onItemSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            emptyMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 16,
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = (constraints.maxWidth / 130).floor();
        if (crossAxisCount < 5) {
          crossAxisCount = 5;
        }

        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          physics: const BouncingScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio ?? (2 / 3),
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final title = item['name']?.toString() ??
                item['stream_name']?.toString() ??
                'İsimsiz';
            final coverUrl = item['cover']?.toString() ??
                item['stream_icon']?.toString() ??
                '';

            final String itemId = item['series_id']?.toString() ??
                item['movie_id']?.toString() ??
                item['stream_id']?.toString() ??
                item['id']?.toString() ??
                '';
            
            final MediaType mediaType = item.containsKey('series_id')
                ? MediaType.series
                : (item.containsKey('container_extension') || item.containsKey('rating') || item.containsKey('movie_id')
                    ? MediaType.movie
                    : MediaType.live);

            final isSelected = selectedIds.contains(itemId);

            return _TvPosterCard(
              itemId: itemId,
              mediaType: mediaType,
              title: title,
              coverUrl: coverUrl,
              accentColor: accentColor,
              showTitles: showTitles,
              showProgress: showProgress,
              isSelectionMode: isSelectionMode,
              isSelected: isSelected,
              onSelectionChanged: (selected) {
                if (onItemSelectionChanged != null) {
                  onItemSelectionChanged!(itemId, selected ?? false);
                }
              },
              onLongPress: () {
                if (onItemLongPress != null) {
                  onItemLongPress!(item);
                }
              },
              onTap: () => onItemTap(item),
            );
          },
        );
      },
    );
  }
}

class _TvPosterCard extends ConsumerWidget {
  final String itemId;
  final MediaType mediaType;
  final String title;
  final String coverUrl;
  final Color accentColor;
  final bool showTitles;
  final bool showProgress;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  
  // Seçim modu parametreleri
  final bool isSelectionMode;
  final bool isSelected;
  final ValueChanged<bool?>? onSelectionChanged;

  const _TvPosterCard({
    required this.itemId,
    required this.mediaType,
    required this.title,
    required this.coverUrl,
    required this.accentColor,
    required this.showTitles,
    required this.showProgress,
    required this.onTap,
    this.onLongPress,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interaction = ref.watch(mediaInteractionProvider((itemId, mediaType)));
    final double progress = interaction.watchProgress;
    final String? episodeInfo = interaction.episodeInfo;

    return AppFocusBorder(
      onTap: () {
        if (isSelectionMode) {
          if (onSelectionChanged != null) {
            onSelectionChanged!(!isSelected);
          }
        } else {
          onTap();
        }
      },
      focusedBorderColor: accentColor,
      borderRadius: 8,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Container(
            color: const Color(0xFF151922),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. AFİŞ / LOGO GÖRSELİ
                // Canlı TV kanalları kırpılmasın diye 'contain', film ve diziler 'cover' olarak gösterilir
                CachedPosterImage(
                  imageUrl: coverUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: mediaType == MediaType.live ? BoxFit.contain : BoxFit.cover,
                ),

                // 2. Yalnızca Son İzlenenler'de Sol Üst Köşeye Şık Rozet
                if (!isSelectionMode && mediaType == MediaType.series && showProgress && episodeInfo != null && episodeInfo.isNotEmpty)
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          bottomRight: Radius.circular(6),
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        episodeInfo,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                // 3. SEÇİM MODUNDA SAĞ ÜST KÖŞEDE ONAY KUTUSU
                if (isSelectionMode)
                  Positioned(
                    top: 6,
                    right: 6,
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
                          color: isSelected ? accentColor : Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected ? accentColor : Colors.white70,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                            : null,
                      ),
                    ),
                  ),

                // 4. METİN ARKA PLANI VE BAŞLIK
                if (showTitles)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.65),
                            Colors.black.withValues(alpha: 0.85),
                          ],
                          stops: const [0.0, 0.35, 1.0],
                        ),
                      ),
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),

                // 5. İLERLEME ÇUBUĞU
                if (showProgress && progress > 0.0)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.black.withValues(alpha: 0.4),
                        valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                        minHeight: 3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}