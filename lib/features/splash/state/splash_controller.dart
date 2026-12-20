import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../core/storage/database_service.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/models/profile_model.dart';

final splashControllerProvider = FutureProvider.autoDispose<bool>((ref) async {
  // Splash açılış efekti için kısa bekleme
  await Future.delayed(const Duration(seconds: 2));

  try {
    final isar = DatabaseService.db;
    final profiles = await isar.profileModels.where().findAll();

    if (profiles.isNotEmpty) {
      // Aktif veya ilk profili alıyoruz
      final activeProfile = profiles.firstWhere(
        (p) => p.isActivated == true,
        orElse: () => profiles.first,
      );

      final profileIdStr = activeProfile.id.toString();
      final serverUrl = activeProfile.url;
      final username = activeProfile.username ?? '';
      final password = activeProfile.password ?? '';

      if (serverUrl.isNotEmpty && username.isNotEmpty && password.isNotEmpty) {
        // Sadece EPG (yayın akışı) verisini arka planda güncelliyoruz
        final apiClient = ApiClient();
        final epgData = await apiClient.fetchAllEpg(
          serverUrl: serverUrl,
          username: username,
          password: password,
        );

        if (epgData != null) {
          // Doğru metot adı: saveJsonData
          await DatabaseService.saveJsonData(profileIdStr, 'live_epg', epgData);
        }
      }

      return true;
    }
    
    return false;
  } catch (e) {
    print('>>> Splash EPG Güncelleme Hatası: $e');
    try {
      final isar = DatabaseService.db;
      final count = await isar.profileModels.count();
      return count > 0;
    } catch (_) {
      return false;
    }
  }
});