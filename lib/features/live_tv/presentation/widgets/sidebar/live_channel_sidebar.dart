// lib/features/live_tv/presentation/widgets/sidebar/live_channel_sidebar.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';
import '../../../data/models/live_channel_sidebar_item_model.dart';

class LiveChannelSidebar extends StatefulWidget {
  final String title;
  final Color accentColor;
  
  final List<LiveChannelSidebarItemModel> items;
  
  final String selectedId;
  final ValueChanged<String> onItemSelected;
  final VoidCallback? onBackPressed;
  
  // Kategori alanı için parametreler
  final String selectedCategoryName;
  final bool isCategoryPanelOpen;
  final VoidCallback onCategoryToggle;

  // Arama parametreleri
  final bool isSearching;
  final ValueChanged<bool> onSearchToggled;
  final ValueChanged<String> onSearchQueryChanged;
  final String searchQuery;

  const LiveChannelSidebar({
    super.key,
    required this.title,
    required this.accentColor,
    required this.items,
    required this.selectedId,
    required this.onItemSelected,
    required this.selectedCategoryName,
    required this.isCategoryPanelOpen,
    required this.onCategoryToggle,
    required this.isSearching,
    required this.onSearchToggled,
    required this.onSearchQueryChanged,
    required this.searchQuery,
    this.onBackPressed,
  });

  @override
  State<LiveChannelSidebar> createState() => _LiveChannelSidebarState();
}

class _LiveChannelSidebarState extends State<LiveChannelSidebar> {
  late TextEditingController _searchController;
  late ScrollController _scrollController;

  final FocusNode _searchFocusNode = FocusNode();
  final FocusNode _closeButtonFocusNode = FocusNode();
  final FocusNode _searchButtonFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
    _scrollController = ScrollController();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelectedChannel(animate: false);
    });
  }

  @override
  void didUpdateWidget(covariant LiveChannelSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _searchController.text) {
      _searchController.text = widget.searchQuery;
    }

    if (widget.selectedId != oldWidget.selectedId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSelectedChannel(animate: true);
      });
    }
  }

  void _scrollToSelectedChannel({required bool animate}) {
    if (!_scrollController.hasClients) return;
    
    final index = widget.items.indexWhere((item) => item.id == widget.selectedId);
    if (index != -1) {
      const double itemHeight = 48.0;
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

  void _closeSearch() {
    _searchController.clear();
    widget.onSearchQueryChanged('');
    widget.onSearchToggled(false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchButtonFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.dispose();
    _closeButtonFocusNode.dispose();
    _searchButtonFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ÜST BAŞLIK, GERİ BUTONU VE ARAMA ALANI
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: 0.06),
                width: 1,
              ),
            ),
          ),
          child: widget.isSearching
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
                              if (event is KeyDownEvent) {
                                if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                                  if (_searchController.selection.baseOffset >=
                                      _searchController.text.length) {
                                    _closeButtonFocusNode.requestFocus();
                                    return KeyEventResult.handled;
                                  }
                                }
                                if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                                  FocusScope.of(context).focusInDirection(TraversalDirection.down);
                                  return KeyEventResult.handled;
                                }
                                if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                                  FocusScope.of(context).focusInDirection(TraversalDirection.up);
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
                                hintText: 'Kanal ara...',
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
                              onChanged: widget.onSearchQueryChanged,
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
                            if (widget.onBackPressed != null) ...[
                              _HeaderIconButton(
                                icon: Icons.arrow_back_ios_new_rounded,
                                accentColor: widget.accentColor,
                                onTap: widget.onBackPressed!,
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _HeaderIconButton(
                            icon: Icons.search_rounded,
                            accentColor: widget.accentColor,
                            focusNode: _searchButtonFocusNode,
                            onTap: () {
                              widget.onSearchToggled(true);
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                _searchFocusNode.requestFocus();
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),

        // KATEGORİ ALANI
        if (!widget.isSearching) ...[
          _CategoryToggleButton(
            categoryName: widget.selectedCategoryName,
            isOpen: widget.isCategoryPanelOpen,
            accentColor: widget.accentColor,
            onTap: widget.onCategoryToggle,
          ),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 1, thickness: 1),
        ],

        // KANAL LİSTESİ
        Expanded(
          child: widget.items.isEmpty
              ? Center(
                  child: Text(
                    widget.isSearching ? 'Eşleşen kanal bulunamadı' : 'Kanal bulunamadı',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 13,
                    ),
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  itemCount: widget.items.length,
                  itemBuilder: (context, index) {
                    final item = widget.items[index];
                    final isSelected = item.id == widget.selectedId;

                    return _LiveChannelSidebarTile(
                      item: item,
                      isSelected: isSelected,
                      accentColor: widget.accentColor,
                      onTap: () => widget.onItemSelected(item.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Kategori Aç/Kapat Butonu
class _CategoryToggleButton extends StatelessWidget {
  final String categoryName;
  final bool isOpen;
  final Color accentColor;
  final VoidCallback onTap;

  const _CategoryToggleButton({
    required this.categoryName,
    required this.isOpen,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppFocusBorder(
      activeColor: accentColor,
      borderRadius: BorderRadius.zero,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
        color: isOpen
            ? accentColor.withValues(alpha: 0.15)
            : Colors.transparent,
        child: Row(
          children: [
            Icon(
              Icons.folder_rounded,
              color: accentColor,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                categoryName,
                style: TextStyle(
                  color: isOpen ? accentColor : Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white54,
              size: 13,
            ),
          ],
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
      activeColor: accentColor,
      borderRadius: BorderRadius.circular(4),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          icon,
          size: 20,
          color: Colors.white.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

/// Entegre Kanal Sidebar Tile Bileşeni (Otomatik Ortalamalı Kaydırma Eklendi)
class _LiveChannelSidebarTile extends StatelessWidget {
  final LiveChannelSidebarItemModel item;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  const _LiveChannelSidebarTile({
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
            // Kumanda ile gezinirken seçilen kanalın ekranda otomatik ortalanmasını sağlar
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
                if (item.badgeText != null && item.badgeText!.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? accentColor.withValues(alpha: 0.4)
                          : Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      item.badgeText!,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.6),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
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