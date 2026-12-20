import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_focus_border.dart';
import 'category_settings_modal.dart';

class CategoryHeader extends StatefulWidget {
  final String selectedCategoryName;
  final Color accentColor;
  final bool isTv;
  final bool showTitles;
  final SortOption sortOption;
  final Function(bool showTitles, SortOption sortOption)? onSettingsChanged;
  final ValueChanged<String>? onSearchChanged;

  const CategoryHeader({
    super.key,
    required this.selectedCategoryName,
    required this.accentColor,
    this.isTv= false,
    this.showTitles = true,
    this.sortOption = SortOption.defaultOrder,
    this.onSettingsChanged,
    this.onSearchChanged,
  });

  @override
  State<CategoryHeader> createState() => _CategoryHeaderState();
}

class _CategoryHeaderState extends State<CategoryHeader> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  // TV kumanda odak yönetimi için FocusNode'lar
  final FocusNode _searchFocusNode = FocusNode();
  final FocusNode _closeButtonFocusNode = FocusNode();
  final FocusNode _searchButtonFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _closeButtonFocusNode.dispose();
    _searchButtonFocusNode.dispose();
    super.dispose();
  }

  void _closeSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
      widget.onSearchChanged?.call(''); // Aramayı sıfırla
    });

  }

  @override
  Widget build(BuildContext context) {
    
    return Container(
      height: 48,
      padding: const EdgeInsets.fromLTRB(10, 0, 8, 0),
      decoration: BoxDecoration(
        color: const Color(0xFF151922).withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _isSearching
          ? Focus(
              // TV'de arama açıkken Geri (Back) veya ESC tuşuna basılırsa aramayı kapatır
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
              child: Row(
                children: [
                  // Arama Inputu ve Yön Tuşu Kilit Çözücü
                  Expanded(
                    child: Focus(
                      onKeyEvent: (node, event) {
                        if (event is KeyDownEvent) {
                          // 1. Sağ ok: İmleç en sondaysa çarpı butonuna zıpla
                          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                            if (_searchController.selection.baseOffset >=
                                _searchController.text.length) {
                              _closeButtonFocusNode.requestFocus();
                              return KeyEventResult.handled;
                            }
                          }

                          // 2. Aşağı ok: Arama kutusundan çıkıp alt listeye geçişi sağlar
                          if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                            FocusScope.of(context)
                                .focusInDirection(TraversalDirection.down);
                            return KeyEventResult.handled;
                          }

                          // 3. Yukarı ok: Yukarı yönlü odaklanma
                          if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                            FocusScope.of(context)
                                .focusInDirection(TraversalDirection.up);
                            return KeyEventResult.handled;
                          }
                        }
                        return KeyEventResult.ignored;
                      },
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        autofocus: true,
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                        decoration: InputDecoration(
                          hintText: '${widget.selectedCategoryName} içinde ara...',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.35),
                            fontSize: 11,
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
                          widget.onSearchChanged?.call(val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Aramayı Kapat / İptal Et Butonu
                  _HeaderActionButton(
                    icon: Icons.close_rounded,
                    accentColor: widget.accentColor,
                    focusNode: _closeButtonFocusNode,
                    onTap: _closeSearch,
                  ),
                ],
              ),
            )
          : Row(
              children: [
                // Seçilen Kategori İndikatör Noktası
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: widget.accentColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    widget.selectedCategoryName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Arama Butonu
                _HeaderActionButton(
                  icon: Icons.search_rounded,
                  accentColor: widget.accentColor,
                  focusNode: _searchButtonFocusNode,
                  onTap: () {
                    setState(() {
                      _isSearching = true;
                    });
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _searchFocusNode.requestFocus();
                    });
                  },
                ),
                const SizedBox(width: 4),

                // Filtre / Ayar Butonu
                _HeaderActionButton(
                  icon: Icons.tune_rounded,
                  accentColor: widget.accentColor,
                  onTap: () {
                    showCategorySettingsModal(
                      context,
                      accentColor: widget.accentColor,
                      showTitles: widget.showTitles,
                      sortOption: widget.sortOption,
                      onApply: widget.onSettingsChanged,
                    );
                  },
                ),
              ],
            ),
    );
  }
}

/// TV kumandası odaklanma uyumlu header buton bileşeni (AppFocusBorder entegre edildi)
class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  const _HeaderActionButton({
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
      borderRadius: 8,
      child: Container(
        padding: const EdgeInsets.all(6.0),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Colors.white.withValues(alpha: 0.85),
          size: 20,
        ),
      ),
    );
  }
}