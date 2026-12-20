// lib/features/series/presentation/widgets/series_season_dialog.dart

import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';
import '../providers/series_detail_provider.dart'; // <-- Ortak fonksiyonu buradan dahil ediyoruz

class SeriesSeasonDialog extends StatelessWidget {
  final List seasons;
  final int selectedSeasonIndex;
  final ValueChanged<int> onSeasonSelected;
  final Color accentColor;

  const SeriesSeasonDialog({
    super.key,
    required this.seasons,
    required this.selectedSeasonIndex,
    required this.onSeasonSelected,
    required this.accentColor,
  });

  static Future<void> show({
    required BuildContext context,
    required List seasons,
    required int selectedSeasonIndex,
    required ValueChanged<int> onSeasonSelected,
    required Color accentColor,
  }) {
    // Modal açılmadan önce boş/özel gösterim sezonları yerel olarak da filtreleyelim
    final validSeasons = seasons.where((season) {
      if (season is! Map) return false;
      final count = season['episode_count'] ?? season['episodes_count'];
      if (count != null) {
        final parsed = int.tryParse(count.toString()) ?? 1;
        if (parsed <= 0) return false;
      }
      return true;
    }).toList();

    return showDialog(
      context: context,
      builder: (context) => SeriesSeasonDialog(
        seasons: validSeasons.isNotEmpty ? validSeasons : seasons,
        selectedSeasonIndex: selectedSeasonIndex,
        onSeasonSelected: onSeasonSelected,
        accentColor: accentColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1D212C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C3141), width: 1),
      ),
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Sezon Seçin",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 250),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: seasons.length,
                itemBuilder: (context, index) {
                  final bool isSelected = selectedSeasonIndex == index;
                  final seasonItem = seasons[index];
                  
                  // Ortak format fonksiyonu ile sezon başlığı standartlaştırılıyor
                  final String seasonText = formatSeasonTitle(seasonItem, index);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppFocusBorder(
                      borderRadius: BorderRadius.circular(10),
                      backgroundColor: isSelected ? accentColor.withValues(alpha: 0.2) : const Color(0xFF14161D),
                      focusedBackgroundColor: accentColor.withValues(alpha: 0.3),
                      borderColor: isSelected ? accentColor : const Color(0xFF2C3141),
                      focusedBorderColor: accentColor,
                      focusedBorderWidth: 2,
                      autofocus: isSelected,
                      onTap: () {
                        onSeasonSelected(index);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                seasonText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white70,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isSelected)
                              Icon(Icons.check_rounded, color: accentColor, size: 18),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}