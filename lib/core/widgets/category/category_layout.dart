import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ilcin_tv/core/utils/device_service.dart'; 
import 'category_header.dart';
import 'category_settings_modal.dart';
import 'category_sidebar.dart';
import 'category_sidebar_item_model.dart';

class CategoryLayout extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accentColor;
  final String selectedCategoryId;

  final String? selectedCategoryName;

  final List<CategorySidebarItemModel> sidebarItems;
  final ValueChanged<String> onCategorySelected;
  final Widget gridContentArea;

  // Özel sekmelerin sayıları için harita (Tümü, Favoriler, Yarım Kalanlar vb.)
  final Map<String, int>? specialCounts;

  // Görünüm ve arama ayarları için parametreler
  final bool showTitles;
  final SortOption sortOption;
  final Function(bool showTitles, SortOption sortOption)? onSettingsChanged;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onSelectAll;

  // Sidebar özel sekmelerinin görünürlük bayrakları
  final bool showFavorites;
  final bool showHalfWatched;
  final bool showHistory;
  final bool showSaved;

  // 2. TV kontrolü için opsiyonel parametre
  final bool? isTv;

  const CategoryLayout({
    super.key,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.selectedCategoryId,
    this.selectedCategoryName,
    required this.sidebarItems,
    required this.onCategorySelected,
    required this.gridContentArea,
    this.specialCounts,
    this.showTitles = true,
    this.sortOption = SortOption.defaultOrder,
    this.onSettingsChanged,
    this.onSearchChanged,
    this.onSelectAll,
    this.showFavorites = true,
    this.showHalfWatched = true,
    this.showHistory = true,
    this.showSaved = true,
    this.isTv= false, // Constructor'a eklendi
  });

  /// Seçilen ID'ye göre header'da yazacak ismi performanslı şekilde belirler
  String _resolveCategoryName() {
    if (selectedCategoryName != null && selectedCategoryName!.isNotEmpty) {
      return selectedCategoryName!;
    }

    switch (selectedCategoryId) {
      case 'ALL':
        return 'Tümü';
      case 'FAVORITES':
        return 'Favoriler';
      case 'HISTORY':
        return 'Son İzlenenler';
      case 'HALF_WATCHED':
      
      default:
        final matchedItem = sidebarItems.firstWhere(
          (item) => item.id == selectedCategoryId,
          orElse: () => CategorySidebarItemModel(id: '', name: title),
        );
        return matchedItem.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeHeaderName = _resolveCategoryName();

    // 3. Dışarıdan isTv verildiyse onu, verilmediyse doğrudan DeviceService'ten okur
    final bool effectiveIsTv = isTv ?? DeviceService.isTV;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFF0F1117),
      body: SafeArea(
        left: false,
        right: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Sol Sidebar: Geri Tuşu ve Ana Başlıklı Kısım
              SizedBox(
                width: 265,
                height: double.infinity,
                child: CategorySidebar(
                  isTv: effectiveIsTv, 
                  accentColor: accentColor,
                  selectedId: selectedCategoryId,
                  items: sidebarItems,
                  onSelected: onCategorySelected,
                  title: title,
                  onBack: () {
                    if (context.canPop()) {
                      context.pop();
                    }
                  },
                  specialCounts: specialCounts,
                  showFavorites: showFavorites,
                  showHalfWatched: showHalfWatched,
                  showHistory: showHistory,
                ),
              ),
              const SizedBox(width: 10),

              // 2. Sağ Taraf: Floating Header ve Altında Grid Content
              Expanded(
                child: Column(
                  children: [
                    // Arama ve Görünüm Ayarları Header'ı
                    CategoryHeader(
                      selectedCategoryName: activeHeaderName,
                      accentColor: accentColor,
                      showTitles: showTitles,
                      sortOption: sortOption,
                      isTv: effectiveIsTv,
                      onSettingsChanged: onSettingsChanged,
                      onSearchChanged: onSearchChanged,
                    ),
                    const SizedBox(height: 10),

                    // İçerik Grid Alanı
                    Expanded(
                      child: gridContentArea,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}