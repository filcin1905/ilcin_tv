import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../../core/storage/database_service.dart';
import '../../auth/data/models/profile_model.dart';

/// 1. Aktif Profili Isar'dan Canlı İzleyen Provider
final activeProfileProvider = StreamProvider<ProfileModel?>((ref) async* {
  final isar = DatabaseService.db;

  // Aktif profil değiştiğinde veya güncellendiğinde otomatik tetiklenir
  yield* isar.profileModels
      .filter()
      .isActivatedEqualTo(true)
      .watch(fireImmediately: true)
      .map((profiles) => profiles.isNotEmpty ? profiles.first : null);
});

/// 2. İnternet Bağlantı Durumunu Anlık İzleyen Provider
final internetStatusProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();

  // İlk durumu kontrol et
  final initialResult = await connectivity.checkConnectivity();
  yield !initialResult.contains(ConnectivityResult.none);

  // Bağlantı değişikliklerini dinle
  yield* connectivity.onConnectivityChanged.map(
    (results) => !results.contains(ConnectivityResult.none),
  );
});