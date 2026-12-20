import 'package:intl/intl.dart';

class DateFormatter {
  static DateTime get trNow {
    return DateTime.now().toUtc().add(const Duration(hours: 3));
  }

  static String formatCurrentTime() {
    return DateFormat('HH:mm').format(trNow);
  }

  static String formatCurrentDate() {
    return DateFormat('dd.MM.yyyy').format(trNow);
  }

  static String getTurkishDay() {
    final dayEn = DateFormat('EEEE').format(trNow);
    const days = {
      'Monday': 'PAZARTESİ',
      'Tuesday': 'SALI',
      'Wednesday': 'ÇARŞAMBA',
      'Thursday': 'PERŞEMBE',
      'Friday': 'CUMA',
      'Saturday': 'CUMARTESİ',
      'Sunday': 'PAZAR',
    };
    return days[dayEn] ?? dayEn.toUpperCase();
  }

  /// ⭐ IPTV üyelik bitiş tarihlerini (Timestamp veya string) formatlayan ortak metot
  static String formatExpirationDate(String? expDate) {
    if (expDate == null || expDate.trim().isEmpty) {
      return "SINIRSIZ";
    }

    final cleanExp = expDate.trim().toLowerCase();

    if (cleanExp == "0" || 
        cleanExp == "unlimited" || 
        cleanExp == "null" || 
        cleanExp == "sınırsız" || 
        cleanExp == "limitsiz") {
      return "SINIRSIZ";
    }

    try {
      final timestamp = int.tryParse(cleanExp);
      if (timestamp != null) {
        if (timestamp <= 0) return "SINIRSIZ";
        
        final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
        return DateFormat('dd.MM.yyyy').format(date);
      }

      final parsedDate = DateTime.tryParse(cleanExp);
      if (parsedDate != null) {
        return DateFormat('dd.MM.yyyy').format(parsedDate);
      }
    } catch (_) {}

    return expDate;
  }
}