// lib/features/home/presentation/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ilcin_tv/core/constants/app_colors.dart';
import 'package:ilcin_tv/core/utils/device_service.dart';
import '../../controllers/sync_controller.dart';
import '../widgets/home_footer.dart';
import '../widgets/home_header.dart';
import '../widgets/main_category_card.dart';
import '../widgets/side_action_button.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    const double columnSpacing = 12.0;
    const double rowSpacing = 28.0; 

    // Cihaz TV ise true döner
    final bool isTv = ref.watch(isTvProvider);

    // Senkronizasyon hatalarını dinleyip bilgilendirelim
    ref.listen<SyncState>(syncControllerProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Senkronizasyon Hatası: ${next.error}'),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    });

    // Senkronizasyon durumlarını dinle
    final syncState = ref.watch(syncControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.2,
            colors: [
              AppColors.backgroundGlow,
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          left: false,
          right: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Column(
              children: [
                // 1. Üst Header
                HomeHeader(
                  onRefresh: () {
                    ref.read(syncControllerProvider.notifier).syncActiveProfile();
                  },
                  onProfileTap: () => context.push('/profiles'),
                  onSettingsTap: () {},
                ),

                const SizedBox(height: rowSpacing),

                // 2. İstatistik Kartları Row Alanı
                SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: "CANLI TV",
                          count: "${syncState.liveCount}",
                          icon: Icons.live_tv_rounded,
                          color: AppColors.liveTv,
                          isActive: syncState.isLiveSyncing,
                          isWaiting: false,
                        ),
                      ),
                      const SizedBox(width: columnSpacing),
                      Expanded(
                        child: StatCard(
                          title: "FİLMLER",
                          count: "${syncState.moviesCount}",
                          icon: Icons.movie_creation_rounded,
                          color: AppColors.movies,
                          isActive: syncState.isMoviesSyncing,
                          isWaiting: syncState.isLiveSyncing,
                        ),
                      ),
                      const SizedBox(width: columnSpacing),
                      Expanded(
                        child: StatCard(
                          title: "DİZİLER",
                          count: "${syncState.seriesCount}",
                          icon: Icons.video_collection_rounded,
                          color: AppColors.series,
                          isActive: syncState.isSeriesSyncing,
                          isWaiting: syncState.isLiveSyncing || syncState.isMoviesSyncing,
                        ),
                      ),
                      const SizedBox(width: columnSpacing),
                      Expanded(
                        child: StatCard(
                          title: "TOPLAM",
                          count: "${syncState.totalCount}",
                          icon: Icons.auto_graph_rounded,
                          color: AppColors.totalStat,
                          isActive: syncState.isSyncing,
                          isWaiting: false,
                          isTotal: true,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: rowSpacing),

                // 3. Ana İçerik ve Tıklanabilir Buton Kartları Alanı
                Expanded(
                  child: Row(
                    children: [
                      // Canlı TV Kartı
                      Expanded(
                        child: MainCategoryCard(
                          autofocus: isTv, // TV'de ilk odak Canlı TV kartına verilir
                          title: "CANLI TV",
                          icon: Icons.live_tv_rounded,
                          accentColor: AppColors.liveTv,
                          onTap: () => context.push('/live-categories'),
                        ),
                      ),
                      const SizedBox(width: columnSpacing),

                      // Filmler Kartı
                      Expanded(
                        child: MainCategoryCard(
                          title: "FİLMLER",
                          icon: Icons.movie_creation_rounded,
                          accentColor: AppColors.movies,
                          onTap: () => context.push('/movies-categories'),
                        ),
                      ),
                      const SizedBox(width: columnSpacing),

                      // Diziler Kartı
                      Expanded(
                        child: MainCategoryCard(
                          title: "DİZİLER",
                          icon: Icons.video_collection_rounded,
                          accentColor: AppColors.series,
                          onTap: () => context.push('/series-categories'),
                        ),
                      ),
                      const SizedBox(width: columnSpacing),

                      // Sağ Yan Butonlar Sütunu (TV ve Mobil Adaptif)
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: SideActionButton(
                                title: "FAVORİLER",
                                icon: Icons.favorite_rounded,
                                accentColor: AppColors.favorites,
                                onTap: () { context.push('/favorites'); },
                              ),
                            ),
                            const SizedBox(height: 8),
                            Expanded(
                              child: SideActionButton(
                                title: "İZLEMEYE DEVAM",
                                icon: Icons.play_circle_fill_rounded,
                                accentColor: AppColors.continueWatching,
                                onTap: () { context.push('/continue_watching'); },
                              ),
                            ),
                            const SizedBox(height: 8),
                            Expanded(
                              child: SideActionButton(
                                // TV'de Çoklu Ekran, mobilde İndirilenler görünür
                                title: isTv ? "ÇOKLU EKRAN" : "İNDİRİLENLER",
                                icon: isTv ? Icons.grid_view_rounded : Icons.download_rounded,
                                accentColor: isTv ? const Color(0xFF5C6BC0) : AppColors.downloadeds,
                                onTap: () {
                                  if (isTv) {
                                    // Çoklu ekran sayfasına yönlendirme (İleride eklendiğinde)
                                    // context.push('/multiview');
                                  } else {
                                    context.push('/downloads');
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: rowSpacing),

                // 4. Alt Footer
                const HomeFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}