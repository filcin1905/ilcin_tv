// lib/features/live_tv/presentation/widgets/sidebar/live_category_sidebar.dart

import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';
import 'package:ilcin_tv/core/widgets/category/category_sidebar_item_model.dart';

class LiveCategorySidebar extends StatefulWidget {
  final List<CategorySidebarItemModel> categoryItems;
  final String selectedCategoryId;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onClose;
  final Color accentColor;

  const LiveCategorySidebar({
    super.key,
    required this.categoryItems,
    required this.selectedCategoryId,
    required this.onCategoryChanged,
    required this.onClose,
    required this.accentColor,
  });

  @override
  State<LiveCategorySidebar> createState() => _LiveCategorySidebarState();
}

class _LiveCategorySidebarState extends State<LiveCategorySidebar> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelectedCategory(animate: false);
    });
  }

  @override
  void didUpdateWidget(covariant LiveCategorySidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedCategoryId != oldWidget.selectedCategoryId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSelectedCategory(animate: true);
      });
    }
  }

  void _scrollToSelectedCategory({required bool animate}) {
    if (!_scrollController.hasClients) return;

    final index = widget.categoryItems.indexWhere((item) => item.id == widget.selectedCategoryId);
    if (index != -1) {
      const double itemHeight = 44.0; // Her bir kategori satırının yaklaşık yüksekliği
      final targetOffset = index * itemHeight;

      final viewportHeight = _scrollController.position.viewportDimension;
      final centeredOffset = targetOffset - (viewportHeight / 2) + (itemHeight / 2);

      final clampedOffset = centeredOffset.clamp(
        _scrollController.position.minScrollExtent,
        _scrollController.position.maxScrollExtent,
      );

      if (animate) {
        _scrollController.animateTo(
          clampedOffset,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
        );
      } else {
        _scrollController.jumpTo(clampedOffset);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      removeBottom: true,
      child: Container(
        width: 260,
        height: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF131720),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.06),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Üst Başlık ve Kapatma Butonu
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withValues(alpha: 0.06),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 4.0),
                      child: Text(
                        "KATEGORİLER",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    _HeaderIconButton(
                      icon: Icons.close_rounded,
                      accentColor: widget.accentColor,
                      onTap: widget.onClose,
                    ),
                  ],
                ),
              ),

              // 2. Kategori Listesi
              Expanded(
                child: widget.categoryItems.isEmpty
                    ? Center(
                        child: Text(
                          'Kategori bulunamadı',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.3),
                            fontSize: 13,
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
                        itemCount: widget.categoryItems.length,
                        itemBuilder: (context, index) {
                          final cat = widget.categoryItems[index];
                          final isSelected = cat.id == widget.selectedCategoryId;

                          return _LiveCategorySidebarTile(
                            item: cat,
                            isSelected: isSelected,
                            accentColor: widget.accentColor,
                            onTap: () => widget.onCategoryChanged(cat.id),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Üst Başlık İkon Butonu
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
      activeColor: accentColor,
      borderRadius: 6.0,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 20,
          color: Colors.white.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

/// Entegre Kategori Sidebar Tile Bileşeni (Otomatik Ortalamalı Kaydırma Eklendi)
class _LiveCategorySidebarTile extends StatelessWidget {
  final CategorySidebarItemModel item;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  const _LiveCategorySidebarTile({
    required this.item,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: AppFocusBorder(
        activeColor: accentColor,
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        builder: (context, isFocused) {
          if (isFocused) {
            // Kumanda ile kategori listesinde gezinirken odaklanan öğeyi tam ortalar
            Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: 0.5,
              alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
            );
          }

          return Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? accentColor.withValues(alpha: 0.22)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.85),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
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