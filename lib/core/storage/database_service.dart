// lib/core/storage/database_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import 'package:ilcin_tv/features/downloads/data/models/download_item_model.dart';
import 'package:ilcin_tv/features/continue_watching/data/models/continue_watching_item_model.dart'; 

class DatabaseService {
  static late Isar _isar;

  /// Isar Veritabanını Başlatır
  static Future<void> initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    if (Isar.instanceNames.isEmpty) {
      _isar = await Isar.open(
        [
          ProfileModelSchema, 
          DownloadItemModelSchema,
          ContinueWatchingItemModelSchema, 
        ],
        directory: dir.path,
      );
    }
  }

  /// Isar DB Erişim Noktası
  static Isar get db => _isar;

  // ================= JSON DOSYA SAKLAMA METOTLARI =================

  /// Profil bazlı özel klasör yolunu getirir
  static Future<Directory> _getProfileDir(String profileId) async {
    final dir = await getApplicationDocumentsDirectory();
    final profileDir = Directory('${dir.path}/profiles/$profileId');
    if (!await profileDir.exists()) {
      await profileDir.create(recursive: true);
    }
    return profileDir;
  }

  /// Büyük JSON verilerini (kategoriler, filmler vb.) dosyaya yazar
  static Future<void> saveJsonData(String profileId, String fileName, dynamic data) async {
    final dir = await _getProfileDir(profileId);
    final file = File('${dir.path}/$fileName.json');
    await file.writeAsString(jsonEncode(data));
  }

  /// Diskteki JSON dosyasını okur
  static Future<dynamic> readJsonData(String profileId, String fileName) async {
    try {
      final dir = await _getProfileDir(profileId);
      final file = File('${dir.path}/$fileName.json');
      if (await file.exists()) {
        final content = await file.readAsString();
        return jsonDecode(content);
      }
    } catch (e) {
      print('JSON okuma hatası ($fileName): $e');
    }
    return null;
  }

  /// Profil silindiğinde hem veritabanı kayıtlarını hem de diskteki tüm fiziksel dosyaları (indirmeler, json'lar) tamamen temizler
  static Future<void> deleteProfileData(String profileId) async {
    // 1. Önce Isar veritabanındaki profile ait ilişkili kayıtları temizleyelim
    try {
      await _isar.writeTxn(() async {
        // İzlemeye Devam Et kayıtlarını sil
        await _isar.continueWatchingItemModels
            .filter()
            .profileIdEqualTo(profileId)
            .deleteAll();

        // İndirilenler kayıtlarını sil
        await _isar.downloadItemModels
            .filter()
            .profileIdEqualTo(profileId)
            .deleteAll();
      });
    } catch (e) {
      print('Veritabanı kayıtları silinirken hata: $e');
    }

    // 2. Ardından profili ve içindeki tüm fiziksel dosyaları (video, afiş, json) diskten tamamen uçuralım
    try {
      final dir = await _getProfileDir(profileId);
      if (await dir.exists()) {
        await dir.delete(recursive: true); // Fiziksel olarak her şeyi siler
      }
    } catch (e) {
      print('Fiziksel dosyalar silinirken hata: $e');
    }
  }

  // ================= İNDİRME DOSYA YOLU YÖNETİMİ =================

  /// Aktif profile özel indirmeler klasör yolunu getirir
  static Future<Directory> getProfileDownloadDir(String profileId) async {
    final profileDir = await _getProfileDir(profileId);
    final downloadDir = Directory('${profileDir.path}/downloads');
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }
    return downloadDir;
  }
}