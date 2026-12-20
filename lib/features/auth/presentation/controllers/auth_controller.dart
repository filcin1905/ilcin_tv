// lib/features/auth/presentation/controllers/auth_controller.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../../core/storage/database_service.dart';
import '../../data/services/xtream_auth_service.dart';
import '../../data/services/m3u_auth_service.dart'; // <-- M3U Servisi eklendi
import '../../data/models/profile_model.dart';

/// 1. Veritabanındaki profilleri canlı dinleyen Stream Provider
final profilesStreamProvider = StreamProvider<List<ProfileModel>>((ref) {
  final isar = DatabaseService.db;
  return isar.profileModels.where().watch(fireImmediately: true);
});

/// 2. Auth Controller Provider
final authControllerProvider = AsyncNotifierProvider<AuthController, void>(() {
  return AuthController();
});

class AuthController extends AsyncNotifier<void> {
  final XtreamAuthService _xtreamAuthService = XtreamAuthService();
  final M3uAuthService _m3uAuthService = M3uAuthService(); // <-- M3U Servis örneği

  @override
  Future<void> build() async {
    // Başlangıç durumu
  }

  // ==========================================
  // XTREAM İŞLEMLERİ
  // ==========================================

  /// Yeni Xtream Profil Ekleme
  Future<bool> loginAndSaveXtream({
    required String profileName,
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    state = const AsyncValue.loading();

    try {
      final isar = DatabaseService.db;

      final existingProfile = await isar.profileModels
          .filter()
          .nameEqualTo(profileName)
          .findFirst();

      if (existingProfile != null) {
        state = const AsyncValue.data(null);
        print('>>> İŞLEM HATASI: Bu isimde bir profil zaten mevcut!');
        return false;
      }

      final newProfile = ProfileModel(
        name: profileName,
        type: 'xtream',
        url: serverUrl,
        username: username,
        password: password,
        isActivated: true,
      );

      final success = await _xtreamAuthService.loginAndVerifyProfile(profile: newProfile);

      if (!success) {
        state = const AsyncValue.data(null);
        return false;
      }

      // Diğer eski profilleri pasife al
      await _deactivateOtherProfiles(profileName);

      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      print('>>> İŞLEM HATASI (Xtream Kayıt): $e');
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Xtream Profil Güncelleme
  Future<bool> updateXtreamProfile({
    required ProfileModel profile,
    required String newName,
    required String newServerUrl,
    required String newUsername,
    required String newPassword,
  }) async {
    state = const AsyncValue.loading();

    try {
      final isar = DatabaseService.db;

      if (profile.name != newName) {
        final existingProfile = await isar.profileModels
            .filter()
            .nameEqualTo(newName)
            .findFirst();

        if (existingProfile != null) {
          state = const AsyncValue.data(null);
          return false;
        }
      }

      final updatedProfile = profile.copyWith(
        name: newName,
        url: newServerUrl,
        username: newUsername,
        password: newPassword,
      );

      final success = await _xtreamAuthService.loginAndVerifyProfile(profile: updatedProfile);

      if (!success) {
        state = const AsyncValue.data(null);
        return false;
      }

      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      print('>>> İŞLEM HATASI (Xtream Güncelleme): $e');
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  // ==========================================
  // M3U İŞLEMLERİ
  // ==========================================

  /// Yeni M3U Profil Ekleme
  Future<bool> loginAndSaveM3u({
    required String profileName,
    required String m3uUrl,
  }) async {
    state = const AsyncValue.loading();

    try {
      final isar = DatabaseService.db;

      // Aynı isimde profil var mı kontrol et
      final existingProfile = await isar.profileModels
          .filter()
          .nameEqualTo(profileName)
          .findFirst();

      if (existingProfile != null) {
        state = const AsyncValue.data(null);
        print('>>> İŞLEM HATASI: Bu isimde bir profil zaten mevcut!');
        return false;
      }

      // Yeni M3U profil taslağı
      final newProfile = ProfileModel(
        name: profileName,
        type: 'm3u',
        url: m3uUrl,
        isActivated: true,
      );

      // Doğrula ve kaydet
      final success = await _m3uAuthService.loginAndVerifyProfile(profile: newProfile);

      if (!success) {
        state = const AsyncValue.data(null);
        return false;
      }

      // Diğer eski profilleri pasife al
      await _deactivateOtherProfiles(profileName);

      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      print('>>> İŞLEM HATASI (M3U Kayıt): $e');
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// M3U Profil Güncelleme
  Future<bool> updateM3uProfile({
    required ProfileModel profile,
    required String newName,
    required String newM3uUrl,
  }) async {
    state = const AsyncValue.loading();

    try {
      final isar = DatabaseService.db;

      if (profile.name != newName) {
        final existingProfile = await isar.profileModels
            .filter()
            .nameEqualTo(newName)
            .findFirst();

        if (existingProfile != null) {
          state = const AsyncValue.data(null);
          return false;
        }
      }

      final updatedProfile = profile.copyWith(
        name: newName,
        url: newM3uUrl,
      );

      final success = await _m3uAuthService.loginAndVerifyProfile(profile: updatedProfile);

      if (!success) {
        state = const AsyncValue.data(null);
        return false;
      }

      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      print('>>> İŞLEM HATASI (M3U Güncelleme): $e');
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  // ==========================================
  // ORTAK YÖNETİM METOTLARI
  // ==========================================

  /// Profil Silme (Geriye kalan ilk profili otomatik aktif yapar)
  Future<bool> deleteProfile(Id id) async {
    state = const AsyncValue.loading();

    try {
      final isar = DatabaseService.db;
      
      // Hangi tip profil olduğunu bul ve ilgili servisle sil
      final profile = await isar.profileModels.get(id);
      if (profile != null) {
        if (profile.type == 'm3u') {
          await _m3uAuthService.deleteProfile(id);
        } else {
          await _xtreamAuthService.deleteProfile(id);
        }
      }

      // Eğer hiç aktif profil kalmadıysa kalan ilk profili aktif yap
      final activeProfile = await isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .findFirst();

      if (activeProfile == null) {
        final remainingProfile = await isar.profileModels.where().findFirst();
        if (remainingProfile != null) {
          await activateProfile(remainingProfile.id);
        }
      }

      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      print('>>> İŞLEM HATASI (Silme): $e');
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Seçilen Profili Aktif Yapma (Optimizasyonlu)
  Future<void> activateProfile(Id id) async {
    final isar = DatabaseService.db;
    await isar.writeTxn(() async {
      final profiles = await isar.profileModels.where().findAll();
      for (var p in profiles) {
        bool shouldBeActive = (p.id == id);
        if (p.isActivated != shouldBeActive) {
          p.isActivated = shouldBeActive;
          await isar.profileModels.put(p);
        }
      }
    });
  }

  /// Yardımcı: Yeni eklenen hariç diğer profilleri pasife alır
  Future<void> _deactivateOtherProfiles(String activeProfileName) async {
    final isar = DatabaseService.db;
    await isar.writeTxn(() async {
      final existingProfiles = await isar.profileModels.where().findAll();
      for (var profile in existingProfiles) {
        if (profile.name != activeProfileName) {
          profile.isActivated = false;
          await isar.profileModels.put(profile);
        }
      }
    });
  }
}