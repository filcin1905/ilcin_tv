// lib/features/favorites/presentation/screens/favorites_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilcin_tv/core/constants/app_colors.dart';
import 'package:ilcin_tv/core/widgets/list_view/section_sidebar.dart';
import 'package:ilcin_tv/core/widgets/list_view/section_header.dart';
import 'package:ilcin_tv/core/widgets/category/category_grid_view.dart';
import 'package:ilcin_tv/core/utils/app_dialogs.dart';
import '../controllers/favorites_provider.dart';

final favoritesFilterProvider = StateProvider.autoDispose<String>((ref) => 'Tümü');

// Seçim modu ve seçilen öğe ID'leri için Provider'lar
final favoritesSelectionModeProvider = StateProvider.autoDispose<bool>((ref) => false);
final favoritesSelectedIdsProvider = StateProvider.autoDispose<Set<String>>((ref) => {});

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFilter = ref.watch(favoritesFilterProvider);
    final countsAsync = ref.watch(favoritesCountsProvider);
    final itemsAsync = ref.watch(favoritesItemsProvider(selectedFilter));

    final isSelectionMode = ref.watch(favoritesSelectionModeProvider);
    final selectedIds = ref.watch(favoritesSelectedIdsProvider);

    final counts = countsAsync.valueOrNull ?? const FavoritesCounts();

   

    // Filtreye göre dinamik Kart Oranı: Canlı TV seçiliyse 1.0 (kare), aksi halde 2/3 (dikey)
    final double gridAspectRatio = selectedFilter == 'Canlı TV' ? 1.0 : (2 / 3);

    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [
            // 1. Sol Sidebar
            SectionSidebar(
              title: 'FAVORİLER',
              selectedFilter: selectedFilter,
              onFilterChanged: (filter) {
                ref.read(favoritesFilterProvider.notifier).state = filter;
                ref.read(favoritesSelectionModeProvider.notifier).state = false;
                ref.read(favoritesSelectedIdsProvider.notifier).state = {};
              },
              onBackPressed: () => context.pop(),
              totalCount: counts.total,
              movieCount: counts.movies,
              seriesCount: counts.series,
              liveCount: counts.live,
              accentColor: AppColors.continueWatching,
              showStorageCard: false,
            ),
            const SizedBox(width: 10),

            // 2. Sağ Ana İçerik Alanı
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: selectedFilter,
                    accentColor: AppColors.continueWatching,
                    isSelectionMode: isSelectionMode,
                    selectedCount: selectedIds.length,
                    onToggleSelectionMode: () {
                      final currentMode = ref.read(favoritesSelectionModeProvider);
                      ref.read(favoritesSelectionModeProvider.notifier).state = !currentMode;
                      ref.read(favoritesSelectedIdsProvider.notifier).state = {};
                    },
                    onBatchActionPressed: () {
                      if (selectedIds.isEmpty) return;
                      AppDialogs.showConfirmDialog(
                        context,
                        title: 'Seçilenleri Kaldır',
                        content: '${selectedIds.length} öğe favorilerden kaldırılacak. Emin misiniz?',
                        confirmText: 'Kaldır',
                        confirmColor: Colors.redAccent,
                        onConfirm: () async {
                          await ref.read(favoritesControllerProvider.notifier).removeSelectedFavorites(
                                selectedIds,
                                selectedFilter,
                              );

                          ref.read(favoritesSelectionModeProvider.notifier).state = false;
                          ref.read(favoritesSelectedIdsProvider.notifier).state = {};
                          
                          ref.invalidate(favoritesItemsProvider(selectedFilter));

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Seçilen içerikler favorilerden kaldırıldı.')),
                            );
                          }
                        },
                      );
                    },
                    onMenuSelected: (value) {
                      if (value == 'clear_all_favorites') {
                        AppDialogs.showConfirmDialog(
                          context,
                          title: 'Tümünü Favorilerden Kaldır',
                          content: '$selectedFilter kategorisindeki tüm içerikler favorilerden kaldırılacak. Emin misiniz?',
                          confirmText: 'Kaldır',
                          confirmColor: Colors.redAccent,
                          onConfirm: () async {
                            await ref.read(favoritesControllerProvider.notifier).clearAllFavorites(
                                  selectedFilter,
                                );

                            ref.read(favoritesSelectionModeProvider.notifier).state = false;
                            ref.read(favoritesSelectedIdsProvider.notifier).state = {};

                            ref.invalidate(favoritesItemsProvider(selectedFilter));

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('$selectedFilter kategorisindeki tüm favoriler temizlendi.')),
                              );
                            }
                          },
                        );
                      }
                    },
                    menuItems: [
                      const PopupMenuItem<String>(
                        value: 'clear_all_favorites',
                        child: Row(
                          children: [
                            Icon(Icons.delete_sweep_rounded, color: Colors.redAccent, size: 16),
                            SizedBox(width: 8),
                            Text('Tümünü Kaldır', style: TextStyle(color: Colors.white, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Grid İçerik Alanı
                  Expanded(
                    child: itemsAsync.when(
                      data: (items) {
                        return CategoryGridView(
                          items: items,
                          accentColor: AppColors.continueWatching,
                          emptyMessage: 'Bu kategoride henüz favori içerik bulunmuyor.',
                          showTitles: true,
                          showProgress: false,
                          childAspectRatio: gridAspectRatio, // <-- Dinamik Oran
                          isSelectionMode: isSelectionMode,
                          selectedIds: selectedIds,
                          onItemSelectionChanged: (itemId, isSelected) {
                            final currentSet = Set<String>.from(ref.read(favoritesSelectedIdsProvider));
                            if (isSelected) {
                              currentSet.add(itemId);
                            } else {
                              currentSet.remove(itemId);
                            }
                            ref.read(favoritesSelectedIdsProvider.notifier).state = currentSet;
                          },
                          onItemLongPress: (item) {
                            if (!isSelectionMode) {
                              ref.read(favoritesSelectionModeProvider.notifier).state = true;
                              final itemId = item['series_id']?.toString() ??
                                  item['movie_id']?.toString() ??
                                  item['stream_id']?.toString() ??
                                  item['id']?.toString() ??
                                  '';
                              if (itemId.isNotEmpty) {
                                ref.read(favoritesSelectedIdsProvider.notifier).state = {itemId};
                              }
                            }
                          },
                          onItemTap: (item) {
                            final itemId = item['series_id']?.toString() ??
                                item['movie_id']?.toString() ??
                                item['stream_id']?.toString() ??
                                item['id']?.toString() ??
                                '';

                            if (isSelectionMode) {
                              if (itemId.isNotEmpty) {
                                final currentSet = Set<String>.from(ref.read(favoritesSelectedIdsProvider));
                                if (currentSet.contains(itemId)) {
                                  currentSet.remove(itemId);
                                } else {
                                  currentSet.add(itemId);
                                }
                                ref.read(favoritesSelectedIdsProvider.notifier).state = currentSet;
                              }
                            } else {
                              final isSeries = item.containsKey('series_id');
                              final isMovie = item.containsKey('container_extension') || item.containsKey('rating') || item.containsKey('movie_id');
                              
                              if (isSeries) {
                                context.push(
                                  '/series-detail',
                                  extra: {
                                    'series': item,
                                    'accentColor': AppColors.continueWatching,
                                  },
                                );
                              } else if (isMovie) {
                                context.push(
                                  '/movies-detail',
                                  extra: {
                                    'movie': item,
                                    'accentColor': AppColors.continueWatching,
                                  },
                                );
                              } else {
                                context.push(
                                  '/live-detail',
                                  extra: {
                                    ...item,
                                    'accentColor': AppColors.continueWatching,
                                  },
                                );
                              }
                            }
                          },
                        );
                      },
                      loading: () => const Center(
                        child: CircularProgressIndicator(color: AppColors.continueWatching),
                      ),
                      error: (err, stack) => Center(
                        child: Text(
                          'Hata oluştu: $err',
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}