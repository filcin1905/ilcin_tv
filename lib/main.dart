// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'app.dart';
import 'core/storage/database_service.dart';
import 'core/utils/device_service.dart';

void main() async {
  // 1. Flutter binding'ini yakalayın ve native splash'i ekranda kilitleyin
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    // 2. Ağır başlangıç işlemlerini güvenle arka planda tamamlayın
    await DatabaseService.initialize();
    await DeviceService.init();

    // 3. Tam ekran ve yatay mod (Landscape) ayarları
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  } catch (e) {
    debugPrint('>>> Başlangıç Servis Hatası: $e');
  }

  // 4. Her şey hazır olduğunda splash ekranını kaldırıp uygulamayı başlatın
  FlutterNativeSplash.remove();

  runApp(
    const ProviderScope(
      child: IlcinTvApp(),
    ),
  );
}