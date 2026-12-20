// lib/features/auth/data/services/m3u_auth_service.dart

import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import 'package:http/http.dart' as http;

class M3uAuthService {
  /// M3U URL adresinin erişilebilir olup olmadığını doğrular ve veritabanına kaydeder
  Future<bool> loginAndVerifyProfile({
    required ProfileModel profile,
  }) async {
    try {
      final url = profile.url;

      if (url.isEmpty) {
        print('Hata: M3U URL adresi boş olamaz.');
        return false;
      }

      print('M3U URL bağlantısı doğrulanıyor: $url');

      // URL'nin erişilebilir olup olmadığını hafif bir HEAD veya GET isteği ile test edebiliriz
      try {
        final uri = Uri.parse(url);
        final response = await http.get(uri).timeout(const Duration(seconds: 10));
        
        if (response.statusCode != 200) {
          print('M3U Bağlantı Hatası: HTTP ${response.statusCode}');
          // Bazı IPTV sağlayıcıları GET isteklerinde kısıtlama koyabilir, 
          // bu yüzden kritik hata olsa bile esnek tutulabilir ama 200 idealdir.
        }
      } catch (e) {
        print('M3U URL erişim uyarısı (Yine de kaydediliyor): $e');
      }

      // Veritabanına kaydet
      int savedId = 0;
      await DatabaseService.db.writeTxn(() async {
        savedId = await DatabaseService.db.profileModels.put(profile);
      });

      final profileId = savedId.toString();
      print('M3U Profil veritabanına eklendi. ID: $profileId');
      return true;
    } catch (e, stack) {
      print('M3U profil kayıt hatası: $e');
      print('Stacktrace: $stack');
      return false;
    }
  }

  /// M3U Profilini ve ilişkili verilerini siler
  Future<void> deleteProfile(int profileId) async {
    try {
      final String profileIdStr = profileId.toString();

      await DatabaseService.db.writeTxn(() async {
        await DatabaseService.db.profileModels.delete(profileId);
      });

      await DatabaseService.deleteProfileData(profileIdStr);
      print('M3U Profil ($profileId) ve verileri tamamen silindi.');
    } catch (e, stack) {
      print('M3U profil silinirken hata oluştu: $e');
      print('Stacktrace: $stack');
    }
  }
}