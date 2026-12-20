import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_focus_border.dart';
import 'category_sidebar_item_model.dart';

class CategorySidebar extends StatefulWidget {
  final List<CategorySidebarItemModel> items;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final Color accentColor;

  // Özel sekmelerin sayılarını dışarıdan alabilmek için
  final Map<String, int>? specialCounts;

  final String title;
  final VoidCallback? onBack;

  // Hangi özel sekmelerin gösterileceğini kontrol eden bayraklar
  final bool showFavorites;
  final bool showHalfWatched;
  final bool showHistory;

  // TV otomatik odaklanma kontrolü için eklendi
  final bool isTv;

  const CategorySidebar({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelected,
    required this.accentColor,
    this.specialCounts,
    required this.title,
    this.onBack,
    this.showFavorites = true,
    this.showHalfWatched = true,
    this.showHistory = true,
    this.isTv = false, // Constructor'a eklendi
  });

  @override
  State<CategorySidebar> createState() => _CategorySidebarState();
}

class _CategorySidebarState extends State<CategorySidebar> {
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();
  final FocusNode _closeButtonFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _closeButtonFocusNode.dispose();
    super.dispose();
  }

  void _closeSearch() {
    setState(() {
      _isSearching = false;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredServerItems = widget.items.where((item) {
      if (_searchQuery.isEmpty) return true;
      return item.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    final List<CategorySidebarItemModel> specialItems = [
      CategorySidebarItemModel(
        id: 'ALL',
        name: 'Tümü',
        count: widget.specialCounts?['ALL'],
      ),
      if (widget.showFavorites)
        CategorySidebarItemModel(
          id: 'FAVORITES',
          name: 'Favoriler',
          count: widget.specialCounts?['FAVORITES'],
        ),
      if (widget.showHistory)
        CategorySidebarItemModel(
          id: 'HISTORY',
          name: 'Son İzlenenler',
          count: widget.specialCounts?['HISTORY'],
        ),
    ];

    final specialCount = specialItems.length;
    final hasDivider = specialCount > 0;
    final serverCount = filteredServerItems.isEmpty ? 1 : filteredServerItems.length;
    final totalItemCount = specialCount + (hasDivider ? 1 : 0) + serverCount;

    return Container(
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
          // ÜST BAŞLIK / ARAMA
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
            child: _isSearching
                ? Focus(
                    onKeyEvent: (node, event) {
                      if (event is KeyDownEvent) {
                        if (event.logicalKey == LogicalKeyboardKey.escape ||
                            event.logicalKey == LogicalKeyboardKey.goBack) {
                          _closeSearch();
                          return KeyEventResult.handled;
                        }
                      }
                      return KeyEventResult.ignored;
                    },
                    child: SizedBox(
                      height: 40,
                      child: Row(
                        children: [
                          Expanded(
                            child: Focus(
                              onKeyEvent: (node, event) {
                                if (event is KeyDownEvent &&
                                    event.logicalKey == LogicalKeyboardKey.arrowRight) {
                                  if (_searchController.selection.baseOffset >=
                                      _searchController.text.length) {
                                    _closeButtonFocusNode.requestFocus();
                                    return KeyEventResult.handled;
                                  }
                                }
                                return KeyEventResult.ignored;
                              },
                              child: TextField(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                autofocus: true,
                                style: const TextStyle(color: Colors.white, fontSize: 13),
                                decoration: InputDecoration(
                                  hintText: 'Kategori ara...',
                                  hintStyle: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.35),
                                    fontSize: 13,
                                  ),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  fillColor: Colors.white.withValues(alpha: 0.05),
                                  filled: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                onChanged: (val) {
                                  setState(() {
                                    _searchQuery = val;
                                  });
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _HeaderIconButton(
                            icon: Icons.close,
                            accentColor: widget.accentColor,
                            focusNode: _closeButtonFocusNode,
                            onTap: _closeSearch,
                          ),
                        ],
                      ),
                    ),
                  )
                : SizedBox(
                    height: 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              if (widget.onBack != null) ...[
                                _HeaderIconButton(
                                  icon: Icons.arrow_back_ios_new_rounded,
                                  accentColor: widget.accentColor,
                                  onTap: widget.onBack!,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Text(
                                  widget.title,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.95),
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
                        _HeaderIconButton(
                          icon: Icons.search_rounded,
                          accentColor: widget.accentColor,
                          onTap: () {
                            setState(() {
                              _isSearching = true;
                            });
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              _searchFocusNode.requestFocus();
                            });
                          },
                        ),
                      ],
                    ),
                  ),
          ),

          // SANAL LİSTE
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              itemCount: totalItemCount,
              itemBuilder: (context, index) {
                // 1. ÖZEL SABİT KATEGORİLER
                if (index < specialCount) {
                  final item = specialItems[index];
                  return _SidebarTile(
                    item: item,
                    
                    isSelected: item.id == widget.selectedId,
                    autofocus: widget.isTv && index == 0, 
                    accentColor: widget.accentColor,
                    onTap: () => widget.onSelected(item.id),
                  );
                }

                // 2. AYIRICI ÇİZGİ
                if (hasDivider && index == specialCount) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                    child: Divider(color: Color(0xFF262A36), height: 1),
                  );
                }

                // 3. SUNUCU KATEGORİLERİ VEYA BOŞ DURUM
                final serverIndex = index - specialCount - (hasDivider ? 1 : 0);

                if (filteredServerItems.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    
                    child: Center(
                      child: Text(
                        'Kategori bulunamadı',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }

                final item = filteredServerItems[serverIndex];
                return _SidebarTile(
                  item: item,
                  isSelected: item.id == widget.selectedId,
                  autofocus: widget.isTv && index == 0,
                  accentColor: widget.accentColor,
                  onTap: () => widget.onSelected(item.id),
                );
              },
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
  final FocusNode? focusNode;

  const _HeaderIconButton({
    required this.icon,
    required this.accentColor,
    required this.onTap,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return AppFocusBorder(
      focusNode: focusNode,
      onTap: onTap,
      focusedBorderColor: accentColor,
      borderRadius: 6,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 18,
          color: Colors.white.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  final CategorySidebarItemModel item;
  final bool isSelected;
  final bool autofocus;
  final Color accentColor;
  final VoidCallback onTap;

  const _SidebarTile({
    required this.item,
    required this.isSelected,
    this.autofocus = false,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: AppFocusBorder(
        autofocus: autofocus,
        onTap: onTap,
        focusedBorderColor: accentColor,
        borderRadius: BorderRadius.circular(8),
        builder: (context, isFocused) {
          if (isFocused) {
            // Odaklanan elemanı ekranın / listenin tam ortasına kaydırır
            Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: 0.5, // 0.5 = Listenin Tam Ortası
              alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
            );
          }

          return AnimatedContainer(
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
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                if (item.count != null) ...[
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
                      '${item.count}',
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white60,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}