import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';

class LiveLocalDataSource {
  Future<ProfileModel?> getActiveProfile() async {
    try {
      final isar = DatabaseService.db;
      return await isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .findFirst();
    } catch (e) {
      debugPrint('Aktif profil okuma hatası: $e');
      return null;
    }
  }

  Future<List<dynamic>> getCachedData(String profileId, List<String> possibleKeys) async {
    for (var key in possibleKeys) {
      try {
        final data = await DatabaseService.readJsonData(profileId, key);
        if (data is List && data.isNotEmpty) {
          return data;
        }
      } catch (e) {
        debugPrint('Cache okuma hatası ($key): $e');
      }
    }
    return [];
  }

  Future<dynamic> getEpgData(String profileId) async {
    try {
      return await DatabaseService.readJsonData(profileId, 'live_epg') 
          ?? await DatabaseService.readJsonData(profileId, 'epg');
    } catch (e) {
      debugPrint('EPG cache okuma hatası: $e');
      return null;
    }
  }
}