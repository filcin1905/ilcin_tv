import 'package:flutter/material.dart';

import 'package:ilcin_tv/core/widgets/app_focus_border.dart';
import 'package:ilcin_tv/core/utils/device_service.dart';
enum SortOption { defaultOrder, nameAsc, nameDesc, newest }

void showCategorySettingsModal(
  BuildContext context, {
  required Color accentColor,
  bool showTitles = true,
  SortOption sortOption = SortOption.defaultOrder,
  Function(bool showTitles, SortOption sortOption)? onApply,
}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'SettingsModal',
    barrierColor: Colors.black.withValues(alpha: 0.65),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, anim1, anim2) => const SizedBox(),
    transitionBuilder: (context, anim1, anim2, child) {
      return ScaleTransition(
        scale: CurvedAnimation(
          parent: anim1,
          curve: Curves.easeOutCubic,
        ),
        child: FadeTransition(
          opacity: anim1,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: _CategorySettingsDialog(
              accentColor: accentColor,
              initialShowTitles: showTitles,
              initialSortOption: sortOption,
              onApply: onApply,
            ),
          ),
        ),
      );
    },
  );
}

class _CategorySettingsDialog extends StatefulWidget {
  final Color accentColor;
  final bool initialShowTitles;
  final SortOption initialSortOption;
  final Function(bool showTitles, SortOption sortOption)? onApply;
  

  const _CategorySettingsDialog({
    required this.accentColor,
    required this.initialShowTitles,
    required this.initialSortOption,
    this.onApply,
  });

  @override
  State<_CategorySettingsDialog> createState() => _CategorySettingsDialogState();
}

class _CategorySettingsDialogState extends State<_CategorySettingsDialog> {
  late bool _showTitles;
  late SortOption _sortOption;
  
  @override
  void initState() {
    super.initState();
    _showTitles = widget.initialShowTitles;
    _sortOption = widget.initialSortOption;
  }

  void _notifyChanges() {
    if (widget.onApply != null) {
      widget.onApply!(_showTitles, _sortOption);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF151922),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 20,
            spreadRadius: 4,
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Üst Başlık ve Kapatma Butonu
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, color: widget.accentColor, size: 22),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Görünüm Ayarları',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                AppFocusBorder(
                  autofocus: DeviceService.isTV,
                  activeColor: widget.accentColor,
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => Navigator.of(context).pop(),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Colors.white54,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10, height: 1),

          // İçerik Alanı
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. İSİMLERİ GÖSTER/GİZLE
                  AppFocusBorder(
                    activeColor: widget.accentColor,
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      setState(() => _showTitles = !_showTitles);
                      _notifyChanges();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F1117),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kanal / İçerik İsimleri',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Afişlerin altındaki isimleri gösterir',
                                  style: TextStyle(
                                    color: Colors.white38,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _showTitles,
                            activeThumbColor: widget.accentColor,
                            onChanged: (val) {
                              setState(() => _showTitles = val);
                              _notifyChanges();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. SIRALAMA SEÇENEKLERİ
                  const Text(
                    'Sıralama Düzeni',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F1117),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        _buildRadioTile('Varsayılan Sıralama', SortOption.defaultOrder),
                        const Divider(color: Colors.white10, height: 1),
                        _buildRadioTile('İsme Göre (A - Z)', SortOption.nameAsc),
                        const Divider(color: Colors.white10, height: 1),
                        _buildRadioTile('İsme Göre (Z - A)', SortOption.nameDesc),
                        const Divider(color: Colors.white10, height: 1),
                        _buildRadioTile('Son Eklenenler', SortOption.newest),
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

  Widget _buildRadioTile(String title, SortOption option) {
    final isSelected = _sortOption == option;
    return AppFocusBorder(
      activeColor: widget.accentColor,
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        setState(() => _sortOption = option);
        _notifyChanges();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? widget.accentColor : Colors.white38,
              size: 16,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}