// lib/core/utils/storage_helper.dart

import 'dart:io';
import 'package:disk_space_plus/disk_space_plus.dart';
import '../../features/downloads/data/models/download_item_model.dart';

class StorageHelper {
  /// 1. Sadece bizim uygulamanın indirdiği dosya ve posterlerin kapladığı alan (GB)
  static Future<double> calculateAppUsedStorage(List<DownloadItemModel> downloads) async {
    double totalBytes = 0;

    for (var item in downloads) {
      if (item.localPath.isNotEmpty) {
        final file = File(item.localPath);
        if (file.existsSync()) {
          try {
            totalBytes += await file.length();
          } catch (_) {}
        }
      }
      if (item.localPosterPath != null && item.localPosterPath!.isNotEmpty) {
        final posterFile = File(item.localPosterPath!);
        if (posterFile.existsSync()) {
          try {
            totalBytes += await posterFile.length();
          } catch (_) {}
        }
      }
    }

    return totalBytes / (1024 * 1024 * 1024); // Byte -> GB çevrimi
  }

  /// 2. Cihazın toplam depolama kapasitesi (GB)
  static Future<double> getTotalDeviceStorage() async {
    try {
      final diskSpace = DiskSpacePlus();
      double? totalMb = await diskSpace.getTotalDiskSpace;
      if (totalMb != null && totalMb > 0) {
        return totalMb / 1024;
      }
    } catch (_) {}
    return 128.0; // Okunamazsa yedek varsayılan değer
  }

  /// 3. Cihazın boş (kullanılabilir) depolama alanı (GB)
  static Future<double> getFreeDeviceStorage() async {
    try {
      final diskSpace = DiskSpacePlus();
      double? freeMb = await diskSpace.getFreeDiskSpace;
      if (freeMb != null && freeMb >= 0) {
        return freeMb / 1024;
      }
    } catch (_) {}
    return 32.0; // Okunamazsa yedek varsayılan değer
  }
}