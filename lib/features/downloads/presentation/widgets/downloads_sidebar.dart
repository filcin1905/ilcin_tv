// lib/features/downloads/presentation/widgets/downloads_sidebar.dart

import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/constants/app_colors.dart';

class DownloadsSidebar extends StatelessWidget {
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onBackPressed;
  final int totalCount;
  final int movieCount;
  final int seriesCount;
  final Color accentColor;
  final double totalStorageGb; // Cihaz toplam hafıza
  final double freeStorageGb;  // Cihaz boş hafıza
  final double appUsedGb;      // Bizim uygulamanın kapladığı alan

  const DownloadsSidebar({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.onBackPressed,
    required this.totalCount,
    required this.movieCount,
    required this.seriesCount,
    this.accentColor = AppColors.downloadeds,
    this.totalStorageGb = 128.0,
    this.freeStorageGb = 32.0,
    this.appUsedGb = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    // Sistem genelinde kullanılan alan hesaplanır
    final double systemUsedGb = (totalStorageGb - freeStorageGb).clamp(0.0, totalStorageGb);
    final double systemProgress = totalStorageGb > 0 ? (systemUsedGb / totalStorageGb) : 0.0;

    return Container(
      width: 235,
      decoration: BoxDecoration(
        color: const Color(0xFF131720),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // 1. ÜST BAŞLIK
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.white.withValues(alpha: 0.06),
                  width: 1,
                ),
              ),
            ),
            child: SizedBox(
              height: 40,
              child: Row(
                children: [
                  _HeaderIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    accentColor: accentColor,
                    onTap: onBackPressed,
                  ),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'İNDİRİLENLER',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. ORTA FİLTRELEME LİSTESİ
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              children: [
                _SidebarTile(
                  title: 'Tümü',
                  count: totalCount,
                  isSelected: selectedFilter == 'Tümü',
                  accentColor: accentColor,
                  onTap: () => onFilterChanged('Tümü'),
                ),
                const SizedBox(height: 2),
                _SidebarTile(
                  title: 'Filmler',
                  count: movieCount,
                  isSelected: selectedFilter == 'Filmler',
                  accentColor: accentColor,
                  onTap: () => onFilterChanged('Filmler'),
                ),
                const SizedBox(height: 2),
                _SidebarTile(
                  title: 'Diziler',
                  count: seriesCount,
                  isSelected: selectedFilter == 'Diziler',
                  accentColor: accentColor,
                  onTap: () => onFilterChanged('Diziler'),
                ),
              ],
            ),
          ),

          // 3. EN ALTTA GELİŞMİŞ DEPOLAMA KARTI (Cihaz Geneli + Uygulama İndirmeleri)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: 0.06),
                  width: 1,
                ),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.storage_rounded, color: accentColor, size: 16),
                      const SizedBox(width: 8),
                      const Text(
                        'Kapasite',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${systemUsedGb.toStringAsFixed(1)} GB / ${totalStorageGb.toStringAsFixed(1)} GB',
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Sistem Doluluk Çubuğu
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: systemProgress.clamp(0.0, 1.0),
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Uygulamanın İndirmelerine Ait Özel Alan Bilgisi
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Uygulama İndirmeleri:',
                          style: TextStyle(color: Colors.white70, fontSize: 10),
                        ),
                        Text(
                          '${appUsedGb.toStringAsFixed(2)} GB',
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 18,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  final String title;
  final int count;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  const _SidebarTile({
    required this.title,
    required this.count,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? accentColor.withValues(alpha: 0.18)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? accentColor.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    count.toString(),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white60,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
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