// lib/core/player/video_player_service.dart

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:ilcin_tv/core/utils/device_service.dart';

class VideoPlayerService {
  late final Player player;
  late final VideoController videoController;

  VideoPlayerService() {
    try {
      MediaKit.ensureInitialized();
    } catch (_) {}

    // TV, Emülatör ve Mobil cihazlar için en kararlı donanım ivmesi seçimi
    // Emülatörlerde ve bazı TV'lerde 'mediacodec-copy' kilitlenmeye sebep olduğu için 'auto' tercih edilir.
    String hardwareDecoder = 'auto';
    if (DeviceService.isMobile) {
      // Emülatör tespiti veya standart mobil ayrımı
      bool isEmulator = const bool.fromEnvironment('dart.vm.product') == false;
      hardwareDecoder = isEmulator ? 'auto' : 'mediacodec-copy';
    } else if (DeviceService.isDesktop) {
      hardwareDecoder = 'auto';
    }

    player = Player(
      configuration: const PlayerConfiguration(
        bufferSize: 64 * 1024 * 1024, // Canlı yayınlar ve filmler için 64MB buffer
      ),
    );

    try {
      final platform = player.platform as dynamic;

      // 1. Donanım ve Senkronizasyon Ayarları
      platform.setProperty('hwdec', hardwareDecoder);
      platform.setProperty('video-sync', 'audio');
      platform.setProperty('framedrop', 'yes');

      // 2. ÖNBELLEK (CACHE) AYARLARI
      platform.setProperty('cache', 'yes');
      platform.setProperty('demuxer-max-bytes', '128M');
      platform.setProperty('cache-secs', '20');

      // 3. AĞ KOPMASI VE YENİDEN BAĞLANMA (FFmpeg stream-lavf-o)
      platform.setProperty('network-timeout', '15');
      platform.setProperty('stream-lavf-o', 'reconnect=1,reconnect_streamed=1,reconnect_delay_max=5');
    } catch (e) {
      debugPrint("MPV property ayarlama hatası: $e");
    }

    videoController = VideoController(
      player,
      configuration: VideoControllerConfiguration(
        hwdec: hardwareDecoder,
      ),
    );
  }

  Future<void> play(String url) async {
    if (url.isEmpty) return;
    try {
      debugPrint("▶️ Oynatıcı yeni URL açıyor ve oynatıyor: $url");
      await player.open(Media(url), play: true);
    } catch (e) {
      debugPrint("VideoPlayerService oynatma hatası: $e");
    }
  }

  /// Bölüm veya kaynak değiştirirken akışı kilitlemeden tertemiz geçiş yapan metot
  Future<void> changeSource(String url) async {
    if (url.isEmpty) return;
    try {
      debugPrint("🔄 Oynatıcı kaynağı yenileniyor: $url");
      await player.stop();
      await Future.delayed(const Duration(milliseconds: 150));
      await player.open(Media(url), play: true);
      
      // TV ve emülatörlerde oynatmanın askıda kalmasını önlemek için ek güvence
      await Future.delayed(const Duration(milliseconds: 200));
      await player.play();
    } catch (e) {
      debugPrint("VideoPlayerService kaynak değiştirme hatası: $e");
    }
  }

  Future<void> stop() async {
    try {
      await player.stop();
    } catch (e) {
      debugPrint("VideoPlayerService durdurma hatası: $e");
    }
  }

  void dispose() {
    try {
      player.dispose();
    } catch (_) {}
  }
}