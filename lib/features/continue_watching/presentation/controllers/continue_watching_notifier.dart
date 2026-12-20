// lib/features/continue_watching/presentation/controllers/continue_watching_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/continue_watching_local_datasource.dart';
import '../../data/models/continue_watching_item_model.dart';

/// Isar stream tabanlı canlı izlemeye devam et sağlayıcısı
final continueWatchingStreamProvider = StreamProvider.family<List<ContinueWatchingItemModel>, String>(
  (ref, profileId) => ContinueWatchingLocalDatasource.watchContinueWatchingList(profileId),
);

/// Listeden öğe silme işlemlerini yöneten yardımcı sınıf
class ContinueWatchingController {
  static Future<void> removeItem(String mediaId) async {
    await ContinueWatchingLocalDatasource.removeItem(mediaId);
  }
}