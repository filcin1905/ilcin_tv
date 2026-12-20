import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DeviceType { tv, mobile, desktop }

class DeviceService {
  static DeviceType _deviceType = DeviceType.mobile;

  static DeviceType get deviceType => _deviceType;
  static bool get isTV => _deviceType == DeviceType.tv;
  static bool get isMobile => _deviceType == DeviceType.mobile;
  static bool get isDesktop => _deviceType == DeviceType.desktop;

  /// Uygulama başlamadan önce main() fonksiyonunda çağrılmalıdır.
  static Future<void> init() async {
    // 1. Web Platformu Kontrolü
    if (kIsWeb) {
      _deviceType = DeviceType.desktop;
      return;
    }

    // 2. Android TV Kontrolü
    if (Platform.isAndroid) {
      try {
        final deviceInfo = DeviceInfoPlugin();
        final androidInfo = await deviceInfo.androidInfo;

        final isAndroidTV = androidInfo.systemFeatures.contains('android.software.leanback') ||
                            androidInfo.systemFeatures.contains('android.hardware.type.television');

        if (isAndroidTV) {
          _deviceType = DeviceType.tv;
          return;
        }
      } catch (e) {
        debugPrint('DeviceService Android Info Error: $e');
      }
    }

    // 3. Masaüstü ve Mobil İşletim Sistemleri Kontrolü
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      _deviceType = DeviceType.desktop;
    } else {
      _deviceType = DeviceType.mobile;
    }
  }
}

// ==========================================
// Riverpod Provider'ları
// ==========================================

/// Cihazın genel tipini (tv, mobile, desktop) döndüren provider
final deviceTypeProvider = Provider<DeviceType>((ref) {
  return DeviceService.deviceType;
});

/// Cihazın TV olup olmadığını döndüren provider
final isTvProvider = Provider<bool>((ref) {
  return DeviceService.isTV;
});

/// Cihazın Mobil olup olmadığını döndüren provider
final isMobileProvider = Provider<bool>((ref) {
  return DeviceService.isMobile;
});

/// Cihazın Masaüstü olup olmadığını döndüren provider
final isDesktopProvider = Provider<bool>((ref) {
  return DeviceService.isDesktop;
});