import 'package:ilcin_tv/core/network/api_client.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';

class XtreamAuthService {
  final ApiClient _apiClient = ApiClient();

  Future<bool> loginAndVerifyProfile({
    required ProfileModel profile,
  }) async {
    try {
      final serverUrl = profile.url;
      final username = profile.username ?? '';
      final password = profile.password ?? '';

      if (serverUrl.isEmpty || username.isEmpty || password.isEmpty) {
        print('Hata: Profil URL, kullanıcı adı veya şifre boş olamaz.');
        return false;
      }

      print('Profil kimlik doğrulaması başlatılıyor: $serverUrl');

      final authData = await _apiClient.fetchUserInfo(
        serverUrl: serverUrl,
        username: username,
        password: password,
      );

      bool isAuthValid = false;
      String? expDate;

      if (authData != null) {
        // Xtream panel tipine göre user_info objesini esnek yakala
        final Map<String, dynamic> userInfo = authData.containsKey('user_info') && authData['user_info'] is Map
            ? Map<String, dynamic>.from(authData['user_info'])
            : Map<String, dynamic>.from(authData);

        final auth = userInfo['auth'];
        final status = userInfo['status']?.toString().toLowerCase();

        isAuthValid = (auth == 1 ||
            auth == '1' ||
            auth == true ||
            status == 'active' ||
            status == '1');

        if (isAuthValid) {
          final rawExp = userInfo['exp_date'];
          if (rawExp != null) {
            expDate = rawExp.toString();
          }
          print('>>> OKUNAN BİTİŞ TARİHİ (exp_date): $expDate');
        }
      }

      if (isAuthValid) {
        // Profil modelini güncel bitiş tarihi ile kopyala
        final updatedProfile = profile.copyWith(expDate: expDate);

        int savedId = 0;
        await DatabaseService.db.writeTxn(() async {
          savedId = await DatabaseService.db.profileModels.put(updatedProfile);
        });

        final profileId = savedId.toString();
        print('Profil veritabanına eklendi. ID: $profileId, Expiration: $expDate');

        await DatabaseService.saveJsonData(profileId, 'user_info', authData);
        return true;
      } else {
        print('Doğrulama başarısız! Geçerli oturum alınamadı.');
        return false;
      }
    } catch (e, stack) {
      print('Profil giriş hatası: $e');
      print('Stacktrace: $stack');
      return false;
    }
  }

  Future<void> deleteProfile(int profileId) async {
    try {
      final String profileIdStr = profileId.toString();

      await DatabaseService.db.writeTxn(() async {
        await DatabaseService.db.profileModels.delete(profileId);
      });

      await DatabaseService.deleteProfileData(profileIdStr);
      print('Profil ($profileId) ve buna ait tüm içerikler tamamen silindi.');
    } catch (e, stack) {
      print('Profil silinirken hata oluştu: $e');
      print('Stacktrace: $stack');
    }
  }
}