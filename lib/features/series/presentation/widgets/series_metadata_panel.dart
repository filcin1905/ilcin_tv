// movies/presentation/widgets/movie_metadata_panel.dart

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class SeriesMetadataPanel extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isLoading;
  final Color accentColor;
  final VoidCallback onShowCastModal;
  final VoidCallback onShowDescriptionModal;

  const SeriesMetadataPanel({
    super.key,
    required this.data,
    required this.isLoading,
    required this.accentColor,
    required this.onShowCastModal,
    required this.onShowDescriptionModal,
  });

  // Tarih formatını düzenleyen yardımcı fonksiyon (Örn: 2026-01-23 -> 23.01.2026)
  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return '';
    final parts = dateStr.split('-');
    if (parts.length == 3 && parts[0].length == 4) {
      return '${parts[2]}.${parts[1]}.${parts[0]}';
    }
    return dateStr;
  }

  @override
  Widget build(BuildContext context) {
    final info = data['info'] is Map ? data['info'] as Map<String, dynamic> : {};

    final title = data['name'] ?? data['title'] ?? 'İsimsiz İçerik';
    final description = info['plot'] ?? info['description'] ?? data['description'] ?? data['plot'] ?? '';
    final rating = info['rating']?.toString() ?? data['rating']?.toString() ?? info['kinopoisk_rating']?.toString() ?? '';
    final rawDate = info['releasedate'] ?? info['year'] ?? data['year']?.toString() ?? data['releasedate']?.toString() ?? '';
    final formattedDate = _formatDate(rawDate.toString());
    final duration = info['duration'] ?? data['duration']?.toString() ?? data['length']?.toString() ?? '';
    final genre = info['genre'] ?? data['genre'] ?? '';
    final director = info['director'] ?? data['director'] ?? '';
    final cast = info['actors'] ?? info['cast'] ?? data['cast'] ?? '';

    final hasValidRating = rating.isNotEmpty && rating != '0' && rating != '0.0';
    final descriptionStr = description.toString();
    final castStr = cast.toString();

    const labelStyle = TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold, letterSpacing: 0.3);
    const valueStyle = TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.35);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Film / Dizi Adı
        Text(
          title.toString(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
        // Başlık ile etiketler arası dikey boşluk
        const SizedBox(height: 12),

        // Rozetler (Puan, Tarih, Süre, Tür)
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            if (hasValidRating) _buildBadge(icon: Icons.star_rounded, iconColor: Colors.amberAccent, text: rating),
            if (formattedDate.isNotEmpty) _buildBadge(icon: Icons.calendar_today_rounded, text: formattedDate),
            if (duration.toString().isNotEmpty) _buildBadge(icon: Icons.timer_rounded, text: duration.toString()),
            if (genre.toString().isNotEmpty) _buildBadge(text: genre.toString()),
          ],
        ),
        // Etiketler ile alt grup arası dikey boşluk
        const SizedBox(height: 15),

        // Yönetmen
        if (director.toString().isNotEmpty) ...[
          _buildIconInfoRow(Icons.movie_creation_outlined, "Yönetmen", director.toString(), labelStyle, valueStyle),
          const SizedBox(height: 10),
        ],

        // Oyuncular (Max 2 Satır - Taşarsa Inline Link)
        if (castStr.isNotEmpty) ...[
          LayoutBuilder(
            builder: (context, constraints) {
              const actionText = "Tümü";
              const labelText = "Oyuncular: ";

              if (_doesTextFit(fullText: "$labelText$castStr", style: valueStyle, maxWidth: constraints.maxWidth - 24, maxLines: 2)) {
                return _buildMetaRow(Icons.groups_outlined, labelText, castStr, labelStyle, valueStyle, 2);
              }

              final truncated = _getSmartTruncatedText(label: labelText, content: castStr, actionText: "  $actionText", style: valueStyle, maxWidth: constraints.maxWidth - 24, maxLines: 2);

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.groups_outlined, color: Colors.white70, size: 17),
                  const SizedBox(width: 4),
                  Expanded(
                    child: RichText(
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        style: valueStyle,
                        children: [
                          TextSpan(text: labelText, style: labelStyle),
                          TextSpan(text: truncated),
                          TextSpan(
                            text: "  $actionText",
                            style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 13.5),
                            recognizer: TapGestureRecognizer()..onTap = onShowCastModal,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
        ],

        // Açıklama (Max 3 Satır - Taşarsa Inline Link)
        LayoutBuilder(
          builder: (context, constraints) {
            final descText = descriptionStr.isNotEmpty ? descriptionStr : (isLoading ? "Bilgiler yükleniyor..." : "Açıklama yok.");
            const actionText = "Devamı";
            const labelText = "Açıklama: ";

            if (descriptionStr.isEmpty || _doesTextFit(fullText: "$labelText$descText", style: valueStyle, maxWidth: constraints.maxWidth - 24, maxLines: 3)) {
              return _buildMetaRow(Icons.notes_rounded, labelText, descText, labelStyle, valueStyle, 3);
            }

            final truncated = _getSmartTruncatedText(label: labelText, content: descText, actionText: "  $actionText", style: valueStyle, maxWidth: constraints.maxWidth - 24, maxLines: 3);

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.notes_rounded, color: Colors.white70, size: 17),
                const SizedBox(width: 4),
                Expanded(
                  child: RichText(
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: valueStyle,
                      children: [
                        TextSpan(text: labelText, style: labelStyle),
                        TextSpan(text: truncated),
                        TextSpan(
                          text: "  $actionText",
                          style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 13.5),
                          recognizer: TapGestureRecognizer()..onTap = onShowDescriptionModal,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  bool _doesTextFit({required String fullText, required TextStyle style, required double maxWidth, required int maxLines}) {
    final painter = TextPainter(
      text: TextSpan(text: fullText, style: style),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    return !painter.didExceedMaxLines;
  }

  String _getSmartTruncatedText({required String label, required String content, required String actionText, required TextStyle style, required double maxWidth, required int maxLines}) {
    int low = 0;
    int high = content.length;
    int best = 0;

    while (low <= high) {
      int mid = (low + high) ~/ 2;
      String sub = content.substring(0, mid);
      String test = "$label$sub...$actionText";

      final painter = TextPainter(
        text: TextSpan(text: test, style: style),
        maxLines: maxLines,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxWidth);

      if (!painter.didExceedMaxLines) {
        best = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    return "${content.substring(0, best)}...";
  }

  Widget _buildBadge({String? text, IconData? icon, Color? iconColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1D212C),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF2C3141), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: iconColor ?? Colors.white70, size: 13),
            const SizedBox(width: 4),
          ],
          Text(text ?? '', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildIconInfoRow(IconData icon, String labelText, String value, TextStyle labelStyle, TextStyle valueStyle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.white70, size: 17),
        const SizedBox(width: 4),
        Expanded(
          child: RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: valueStyle,
              children: [
                TextSpan(text: "$labelText: ", style: labelStyle),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetaRow(IconData icon, String labelText, String value, TextStyle labelStyle, TextStyle valueStyle, int maxLines) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.white70, size: 17),
        const SizedBox(width: 4),
        Expanded(
          child: RichText(
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: valueStyle,
              children: [
                TextSpan(text: labelText, style: labelStyle),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}