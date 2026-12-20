import 'dart:convert';

class StringHelper {
  /// IPTV'den gelen şüpheli veya base64 metinleri güvenle çözer
  static String decodeText(dynamic text) {
    if (text == null) return '';
    final str = text.toString();
    try {
      return utf8.decode(base64Decode(str));
    } catch (_) {
      return str;
    }
  }

  /// Çok uzun kanal veya film isimlerini "..." ile keser
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}