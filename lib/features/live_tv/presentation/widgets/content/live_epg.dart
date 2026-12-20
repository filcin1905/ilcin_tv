import 'package:flutter/material.dart';

class LiveEpgTile extends StatelessWidget {
  final Map<String, dynamic> program;
  final bool isCurrent;
  final Color accentColor;

  const LiveEpgTile({
    super.key,
    required this.program,
    this.isCurrent = false,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final title = program['title'] ?? '';
    final start = program['start'] ?? '';
    final end = program['end'] ?? '';

    // Şimdiki yayın durumuna göre satır arka planı
    final effectiveBgColor = isCurrent
        ? accentColor.withValues(alpha: 0.15)
        : Colors.transparent;

    return Container(
      width: double.infinity, // Listeyi uçtan uca tamamen doldurur
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: effectiveBgColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            isCurrent
                ? (start.isNotEmpty && end.isNotEmpty
                    ? "$start - $end (Yayında)"
                    : "Şimdi Yayında")
                : "$start - $end",
            style: TextStyle(
              color: isCurrent ? accentColor : Colors.white54,
              fontSize: 11,
              fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}