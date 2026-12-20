// lib/core/widgets/list_view/section_sidebar.dart

import 'package:flutter/material.dart';
import '../app_focus_border.dart';

class SectionSidebar extends StatelessWidget {
  final String title;                    // Ekran başlığı (Örn: 'İNDİRİLENLER', 'İZLEMEYE DEVAM', 'FAVORİLER')
  final String selectedFilter;            // Seçili filtre ('Tümü', 'Filmler', 'Diziler' vb.)
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onBackPressed;
  final int totalCount;
  final int movieCount;
  final int seriesCount;
  final int? liveCount;                   // Canlı TV desteği olan ekranlar için (Örn: Favoriler)
  final Color accentColor;                // Tema rengi (İndirilenler için mavi/yeşil, İzlemeye devam için turuncu vb.)
  final double totalStorageGb;            // Cihaz toplam hafıza (Opsiyonel)
  final double freeStorageGb;             // Cihaz boş hafıza (Opsiyonel)
  final double appUsedGb;                 // Uygulamanın kapladığı alan (Opsiyonel)
  final bool showStorageCard;             // Kapasite kartı gösterilsin mi? (Sadece İndirilenler'de true olur)

  const SectionSidebar({
    super.key,
    required this.title,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.onBackPressed,
    required this.totalCount,
    required this.movieCount,
    required this.seriesCount,
    this.liveCount,
    required this.accentColor,
    this.totalStorageGb = 128.0,
    this.freeStorageGb = 32.0,
    this.appUsedGb = 0.0,
    this.showStorageCard = false,
  });

  @override
  Widget build(BuildContext context) {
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
          // 1. ÜST BAŞLIK VE GERİ BUTONU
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
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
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
                if (liveCount != null) ...[
                  const SizedBox(height: 2),
                  _SidebarTile(
                    title: 'Canlı TV',
                    count: liveCount!,
                    isSelected: selectedFilter == 'Canlı TV',
                    accentColor: accentColor,
                    onTap: () => onFilterChanged('Canlı TV'),
                  ),
                ],
              ],
            ),
          ),

          // 3. EN ALTTA DEPOLAMA KARTI
          if (showStorageCard)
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
    return AppFocusBorder(
      onTap: onTap,
      activeColor: accentColor,
      borderRadius: 6,
      padding: const EdgeInsets.all(6),
      enableScale: false,
      child: Icon(
        icon,
        size: 18,
        color: Colors.white.withValues(alpha: 0.85),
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
      child: AppFocusBorder(
        onTap: onTap,
        activeColor: accentColor,
        borderRadius: 8,
        // isSelected'ı buradan çıkarıp border'ın sadece focus'ta görünmesini sağlıyoruz
        enableScale: false,
        padding: EdgeInsets.zero, // İçeride padding vereceğiz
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

          // Seçiliyse ama odaklanılmadıysa sadece arka plan rengi olsun, border olmasın
          // Odaklanıldıysa AppFocusBorder zaten kendi accent border'ını çizecek.
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: isSelected
                  ? accentColor.withValues(alpha: 0.22)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
          );
        },
      ),
    );
  }
}