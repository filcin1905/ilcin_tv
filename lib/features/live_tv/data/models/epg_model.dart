import 'dart:convert';

class EpgProgramModel {
  final String title;
  final String start;
  final String end;
  final String description;
  final bool isCurrent;

  EpgProgramModel({
    required this.title,
    required this.start,
    required this.end,
    required this.description,
    required this.isCurrent,
  });

  factory EpgProgramModel.fromJson(Map<String, dynamic> json, DateTime now) {
    // Türkçe veya özel karakter bozulmalarını önlemek için güvenli decode
    String decodeText(dynamic text) {
      if (text == null) return '';
      final str = text.toString();
      try {
        return utf8.decode(base64Decode(str));
      } catch (_) {
        return str;
      }
    }

    // Saat formatlama fonksiyonu
    String formatTime(dynamic timeStr) {
      if (timeStr == null) return '';
      final str = timeStr.toString();
      try {
        if (str.contains(' ')) {
          final hm = str.split(' ')[1].split(':');
          if (hm.length >= 2) return "${hm[0]}:${hm[1]}";
        }
        final dt = DateTime.tryParse(str);
        if (dt != null) {
          return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
        }
      } catch (_) {}
      return str;
    }

    final rawTitle = json['title'] ?? json['name'] ?? json['epg_title'];
    final rawDesc = json['description'] ?? json['desc'] ?? json['plot'];
    final startStr = json['start'] ?? json['start_time'] ?? json['start_timestamp'];
    final endStr = json['end'] ?? json['end_time'] ?? json['stop_timestamp'];

    // Başlangıç ve bitiş zamanlarını parse etme
    DateTime? startTime = DateTime.tryParse(startStr?.toString() ?? '');
    DateTime? endTime = DateTime.tryParse(endStr?.toString() ?? '');

    if (startTime == null && startStr != null) {
      final ts = int.tryParse(startStr.toString());
      if (ts != null) startTime = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
    }
    if (endTime == null && endStr != null) {
      final ts = int.tryParse(endStr.toString());
      if (ts != null) endTime = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
    }

    // Şu anki yayın mı kontrolü
    final bool isCurrentTime = startTime != null && 
        endTime != null && 
        now.isAfter(startTime) && 
        now.isBefore(endTime);

    final title = decodeText(rawTitle);

    return EpgProgramModel(
      title: title.isNotEmpty ? title : 'Yayın Programı',
      start: formatTime(startStr),
      end: formatTime(endStr),
      description: decodeText(rawDesc),
      isCurrent: isCurrentTime,
    );
  }
}