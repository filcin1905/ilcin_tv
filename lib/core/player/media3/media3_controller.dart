// lib/core/player/media3/media3_controller.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ilcin_tv/core/player/controls/video_ratio.dart';

class Media3TrackOption {
  final String id;
  final String groupKey;
  final int trackIndex;
  final String label;
  final String language;
  final bool isSelected;

  const Media3TrackOption({
    required this.id,
    required this.groupKey,
    required this.trackIndex,
    required this.label,
    required this.language,
    required this.isSelected,
  });

  factory Media3TrackOption.fromMap(Map<dynamic, dynamic> map) {
    return Media3TrackOption(
      id: map['id']?.toString() ?? '',
      groupKey: map['groupKey']?.toString() ?? '',
      trackIndex: (map['trackIndex'] as num?)?.toInt() ?? 0,
      label: map['label']?.toString() ?? 'Kanal',
      language: map['language']?.toString() ?? '',
      isSelected: map['isSelected'] == true,
    );
  }
}

class Media3Controller extends ChangeNotifier {
  static const MethodChannel _methodChannel = MethodChannel('ilcin_tv/media3_methods');
  static const EventChannel _eventChannel = EventChannel('ilcin_tv/media3_events');

  StreamSubscription<dynamic>? _eventSub;
  bool _isDisposed = false;

  bool isInitialized = false;
  bool isPlaying = false;
  bool isBuffering = false;
  String? errorMessage;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  int videoWidth = 0;
  int videoHeight = 0;
  VideoRatio currentRatio = VideoRatio.fill;

  List<Media3TrackOption> audioTracks = const [];
  List<Media3TrackOption> subtitleTracks = const [];

  Media3Controller() {
    _eventSub = _eventChannel.receiveBroadcastStream().listen(
      _onEvent,
      onError: (Object err) {
        if (_isDisposed) return;
        errorMessage = err.toString();
        isBuffering = false;
        notifyListeners();
      },
    );
  }

  double get aspectRatio {
    if (videoWidth > 0 && videoHeight > 0) {
      return videoWidth / videoHeight;
    }
    return 16 / 9;
  }

  void _onEvent(dynamic event) {
    if (_isDisposed || event is! Map<dynamic, dynamic>) return;
    final type = event['type']?.toString();

    if (type == 'error') {
      errorMessage = event['message']?.toString() ?? 'Oynatıcı hatası';
      isBuffering = false;
      notifyListeners();
      return;
    }

    errorMessage = null;
    isInitialized = event['isInitialized'] == true;
    isPlaying = event['isPlaying'] == true;
    isBuffering = event['isBuffering'] == true;
    position = Duration(milliseconds: (event['positionMs'] as num?)?.toInt() ?? 0);
    duration = Duration(milliseconds: (event['durationMs'] as num?)?.toInt() ?? 0);
    videoWidth = (event['width'] as num?)?.toInt() ?? 0;
    videoHeight = (event['height'] as num?)?.toInt() ?? 0;
    notifyListeners();
  }

  Future<void> open(String url, {Map<String, String>? headers}) async {
    if (_isDisposed) return;
    errorMessage = null;
    isBuffering = true;
    notifyListeners();

    await _methodChannel.invokeMethod<void>('openMedia', {
      'url': url,
      'headers': headers ?? const <String, String>{},
    });
    await setResizeMode(currentRatio);
  }

  Future<void> play() async {
    if (_isDisposed) return;
    await _methodChannel.invokeMethod<void>('play');
  }

  Future<void> pause() async {
    if (_isDisposed) return;
    await _methodChannel.invokeMethod<void>('pause');
  }

  Future<void> togglePlayPause() async {
    if (isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seekTo(Duration target) async {
    if (_isDisposed) return;
    await _methodChannel.invokeMethod<void>('seekTo', {
      'positionMs': target.inMilliseconds.clamp(0, 1 << 62),
    });
  }

  Future<void> setVolume(double volume0to1) async {
    if (_isDisposed) return;
    await _methodChannel.invokeMethod<void>('setVolume', {
      'volume': volume0to1.clamp(0.0, 1.0),
    });
  }

  Future<void> setPlaybackSpeed(double speed) async {
    if (_isDisposed) return;
    await _methodChannel.invokeMethod<void>('setPlaybackSpeed', {
      'speed': speed.clamp(0.25, 2.0),
    });
  }

  Future<void> setResizeMode(VideoRatio ratio) async {
    currentRatio = ratio;
    if (_isDisposed) return;
    final modeName = switch (ratio) {
      VideoRatio.fit => 'fit',
      VideoRatio.fill => 'zoom',
      VideoRatio.stretch => 'stretch',
    };
    await _methodChannel.invokeMethod<void>('setResizeMode', {'mode': modeName});
    notifyListeners();
  }

  Future<void> refreshTracks() async {
    if (_isDisposed) return;
    final result = await _methodChannel.invokeMapMethod<String, dynamic>('getTracks');
    if (result == null || _isDisposed) return;

    final rawAudio = (result['audio'] as List<dynamic>? ?? const []);
    final rawSubs = (result['subtitles'] as List<dynamic>? ?? const []);

    audioTracks = rawAudio
        .whereType()
        .map((item) => Media3TrackOption.fromMap(Map<String, dynamic>.from(item)))
        .toList();

    subtitleTracks = rawSubs
        .whereType()
        .map((item) => Media3TrackOption.fromMap(Map<String, dynamic>.from(item)))
        .toList();

    notifyListeners();
  }

  Future<void> selectAudioTrack(Media3TrackOption track) async {
    if (_isDisposed) return;
    await _methodChannel.invokeMethod<void>('selectAudioTrack', {
      'groupKey': track.groupKey,
      'trackIndex': track.trackIndex,
    });
    await refreshTracks();
  }

  Future<void> selectSubtitleTrack(Media3TrackOption? track) async {
    if (_isDisposed) return;
    await _methodChannel.invokeMethod<void>('selectSubtitleTrack', {
      'groupKey': track?.groupKey,
      'trackIndex': track?.trackIndex,
    });
    await refreshTracks();
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    unawaited(_eventSub?.cancel());
    unawaited(_methodChannel.invokeMethod<void>('dispose'));
    super.dispose();
  }
}