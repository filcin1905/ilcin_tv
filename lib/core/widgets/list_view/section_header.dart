// lib/core/widgets/list_view/section_header.dart

import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class SectionHeader extends StatelessWidget {
  final String title;                    // Sol taraftaki başlık (Örn: 'İndirilenler (10)')
  final Color accentColor;               // Tema rengi (nokta ve odak vurgusu için)
  final ValueChanged<String>? onMenuSelected; // Menüden bir seçenek seçildiğinde tetiklenir
  final List<PopupMenuEntry<String>> menuItems; // Sayfaya özel açılır menü seçenekleri

  // Çoklu Seçim Parametreleri
  final bool isSelectionMode;            // Şu an seçim modunda mı?
  final int selectedCount;               // Kaç öğe seçildi?
  final VoidCallback? onToggleSelectionMode; // "Seç" modunu açma/kapatma tetikleyicisi
  final VoidCallback? onBatchActionPressed;  // Seçilenler üzerinde toplu işlem yapma (örn: Seçilenleri Sil)

  const SectionHeader({
    super.key,
    required this.title,
    required this.accentColor,
    this.onMenuSelected,
    required this.menuItems,
    this.isSelectionMode = false,
    this.selectedCount = 0,
    this.onToggleSelectionMode,
    this.onBatchActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF171B26),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF232838), width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center, // <-- DÜZELTİLDİ
        children: [
          // Sol Taraf: Durum Noktası ve Başlık / Seçim Sayısı
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center, // <-- DÜZELTİLDİ
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSelectionMode ? Colors.orangeAccent : accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                isSelectionMode ? '$selectedCount Öğe Seçildi' : title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          // Sağ Taraf: Normalde Tam Hizanlanmış 3 Nokta Menü, Seçim Modunda İşlem Butonları
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center, // <-- DÜZELTİLDİ
            children: [
              if (isSelectionMode) ...[
                // Seçilenleri Sil / Kaldır Butonu
                if (selectedCount > 0) ...[
                  AppFocusBorder(
                    activeColor: Colors.redAccent,
                    borderRadius: 8,
                    enableScale: false,
                    padding: EdgeInsets.zero,
                    child: InkWell(
                      onTap: onBatchActionPressed,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.delete_sweep_rounded, color: Colors.redAccent, size: 17),
                            SizedBox(width: 4),
                            Text(
                              'Sil',
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],

                // İptal Butonu
                AppFocusBorder(
                  activeColor: accentColor,
                  borderRadius: 8,
                  enableScale: false,
                  padding: EdgeInsets.zero,
                  child: InkWell(
                    onTap: onToggleSelectionMode,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Text(
                        'İptal',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                // Tam Ortalanmış 3 Nokta Menü Butonu
                AppFocusBorder(
                  activeColor: accentColor,
                  borderRadius: 8,
                  enableScale: false,
                  padding: EdgeInsets.zero,
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      color: const Color(0xFF1A1F2C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                      ),
                      offset: const Offset(0, 38),
                      icon: Center(
                        child: Icon(
                          Icons.more_vert_rounded,
                          color: Colors.white.withValues(alpha: 0.85),
                          size: 20,
                        ),
                      ),
                      onSelected: (value) {
                        if (value == 'select_mode') {
                          if (onToggleSelectionMode != null) onToggleSelectionMode!();
                        } else {
                          if (onMenuSelected != null) onMenuSelected!(value);
                        }
                      },
                      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(
                          value: 'select_mode',
                          child: Row(
                            children: [
                              Icon(Icons.checklist_rounded, color: Colors.white70, size: 16),
                              SizedBox(width: 8),
                              Text('Seç', style: TextStyle(color: Colors.white, fontSize: 12)),
                            ],
                          ),
                        ),
                        if (menuItems.isNotEmpty) const PopupMenuDivider(),
                        ...menuItems,
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}