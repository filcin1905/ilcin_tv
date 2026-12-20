// lib/features/auth/providers/active_profile_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';

/// Isar veritabanındaki aktif profili canlı (Stream) olarak dinler.
/// Oynatıcıda bir bölüm/ilerleme yazıldığı an ekranlar otomatik yenilenir.
final activeProfileStreamProvider = StreamProvider.autoDispose<ProfileModel?>((ref) {
  final isar = DatabaseService.db;
  return isar.profileModels
      .filter()
      .isActivatedEqualTo(true)
      .watch(fireImmediately: true)
      .map((list) => list.isNotEmpty ? list.first : null);
});