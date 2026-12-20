// core/player/presentation/custom_video_player.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilcin_tv/features/continue_watching/data/datasources/continue_watching_local_datasource.dart';
import '../domain/media_type.enum.dart';
import '../../providers/media_interaction_provider.dart';
import '../controls/video_ratio.dart';
import '../media3/media3_controller.dart';
import '../media3/media3_video_view.dart';

class CustomVideoPlayer extends ConsumerStatefulWidget {
  final Media3Controller controller;
  final Color accentColor;
  final String? mediaId;
  final String? seriesId;
  final int? seasonNumber;
  final int? episodeNumber;
  final MediaType mediaType;
  final String title;
  final String posterUrl;
  final String? localPosterPath;
  final String? quality;
  final String? duration;
  final VideoRatio currentRatio;
  final double saturation;
  final VoidCallback? onStreamStalled;
  final VoidCallback? onSyncToLive;

  const CustomVideoPlayer({
    super.key,
    required this.controller,
    required this.accentColor,
    this.mediaId,
    this.seriesId,
    this.seasonNumber,
    this.episodeNumber,
    required this.mediaType,
    required this.title,
    required this.posterUrl,
    this.localPosterPath,
    this.quality,
    this.duration,
    this.currentRatio = VideoRatio.fill,
    this.saturation = 1.20,
    this.onStreamStalled,
    this.onSyncToLive,
  });

  @override
  ConsumerState<CustomVideoPlayer> createState() => _CustomVideoPlayerState();
}

class _CustomVideoPlayerState extends ConsumerState<CustomVideoPlayer> {
  bool _hasSeeked = false;
  Timer? _statusCheckTimer;
  Timer? _autoSaveTimer;
  Timer? _bufferMonitorTimer;

  // Canlı yayın buffer / donma takibi
  int _liveBufferingSeconds = 0;
  int _liveStalledSeconds = 0;
  Duration? _lastLivePosition;
  bool _stalledNotified = false;
  VideoRatio? _lastAppliedRatio;

  bool get _isLive => widget.mediaType == MediaType.live;

  @override
  void initState() {
    super.initState();
    _syncRatioIfNeeded();
    _initSeek();
    _startAutoSaveTimer();
    _startBufferMonitor();
  }

  void _syncRatioIfNeeded() {
    if (_lastAppliedRatio == widget.currentRatio) return;
    _lastAppliedRatio = widget.currentRatio;
    widget.controller.setResizeMode(widget.currentRatio);
  }

  @override
  void didUpdateWidget(CustomVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.currentRatio != widget.currentRatio ||
        oldWidget.controller != widget.controller) {
      _syncRatioIfNeeded();
    }

    if (oldWidget.mediaId != widget.mediaId ||
        oldWidget.mediaType != widget.mediaType ||
        oldWidget.seriesId != widget.seriesId ||
        oldWidget.controller != widget.controller) {
      _hasSeeked = false;
      _liveBufferingSeconds = 0;
      _liveStalledSeconds = 0;
      _lastLivePosition = null;
      _stalledNotified = false;
      _statusCheckTimer?.cancel();
      _initSeek();
      _startAutoSaveTimer();
      _startBufferMonitor();
    }
  }

  void _startBufferMonitor() {
    _bufferMonitorTimer?.cancel();
    if (!_isLive) return;

    _bufferMonitorTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isLive) return;

      final ctrl = widget.controller;
      if (!ctrl.isInitialized) return;

      if (ctrl.isBuffering) {
        _liveBufferingSeconds++;
      } else {
        _liveBufferingSeconds = 0;
      }

      if (ctrl.isPlaying && !ctrl.isBuffering) {
        final currentPos = ctrl.position;
        if (_lastLivePosition != null &&
            (currentPos - _lastLivePosition!).abs() < const Duration(milliseconds: 250)) {
          _liveStalledSeconds++;
        } else {
          _liveStalledSeconds = 0;
          _lastLivePosition = currentPos;
        }
      } else {
        _liveStalledSeconds = 0;
        _lastLivePosition = ctrl.position;
      }

      final bool longBuffer = _liveBufferingSeconds >= 9;
      final bool positionFrozen = _liveStalledSeconds >= 7;

      if ((longBuffer || positionFrozen) && !_stalledNotified) {
        _stalledNotified = true;
        widget.onStreamStalled?.call();
      }
    });
  }

  void _initSeek() {
    _statusCheckTimer?.cancel();
    if (!_isLive && (widget.mediaId != null || widget.seriesId != null)) {
      final String lookupId = (widget.mediaId != null && widget.mediaId!.isNotEmpty)
          ? widget.mediaId!
          : (widget.seriesId ?? '');

      if (lookupId.isEmpty) return;

      _statusCheckTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) async {
        if (!mounted) {
          timer.cancel();
          return;
        }

        final ctrl = widget.controller;
        if (ctrl.isInitialized && !_hasSeeked) {
          final Duration duration = ctrl.duration;

          if (duration.inMilliseconds > 0) {
            _hasSeeked = true;
            timer.cancel();

            try {
              final watchItem = await ContinueWatchingLocalDatasource.getItem(lookupId);
              int targetMilliseconds = 0;

              if (watchItem != null && watchItem.lastPositionSeconds > 5) {
                targetMilliseconds = watchItem.lastPositionSeconds * 1000;
              } else {
                final mediaState = ref.read(mediaInteractionProvider((lookupId, widget.mediaType)));
                final progress = mediaState.watchProgress;

                if (progress > 0.0 && progress < 0.98) {
                  targetMilliseconds = (duration.inMilliseconds * progress).toInt();
                }
              }

              if (targetMilliseconds > 0) {
                await Future.delayed(const Duration(milliseconds: 300));
                if (mounted) {
                  await widget.controller.seekTo(Duration(milliseconds: targetMilliseconds));
                  debugPrint('>>> Bölüm kaldığı yerden başlatıldı: ${targetMilliseconds}ms');
                }
              } else {
                debugPrint('>>> Yeni bölüm, normal akışında başlatılıyor.');
              }
            } catch (e) {
              debugPrint('Kaldığı yerden başlatılamadı: $e');
            }
          }
        }
      });
    }
  }

  Future<void> _saveProgress() async {
    if (!mounted || widget.mediaType == MediaType.live) return;

    try {
      final ctrl = widget.controller;
      if (!ctrl.isInitialized) return;

      final int positionSeconds = ctrl.position.inSeconds;

      if (positionSeconds < 60 || !mounted) return;

      final int durationSeconds = ctrl.duration.inSeconds;
      if (durationSeconds <= 0 || !mounted) return;

      final double progress = positionSeconds / durationSeconds;

      final providerKey = (widget.mediaType == MediaType.series &&
              widget.seriesId != null &&
              widget.seriesId!.isNotEmpty)
          ? widget.seriesId!
          : (widget.mediaId ?? '');

      if (providerKey.isNotEmpty && mounted) {
        await ref
            .read(mediaInteractionProvider((providerKey, widget.mediaType)).notifier)
            .updateProgress(
              progress,
              title: widget.title,
              posterUrl: widget.posterUrl,
              episodeId: widget.mediaId ?? '',
              localPosterPath: widget.localPosterPath,
              quality: widget.quality,
              duration: widget.duration,
              seasonNumber: widget.seasonNumber,
              episodeNumber: widget.episodeNumber,
              parentSeriesId: widget.seriesId,
              lastPositionSeconds: positionSeconds,
            );
        debugPrint('💾 İlerleme başarıyla kaydedildi: Bölüm ${widget.episodeNumber} - ${positionSeconds}sn');
      }
    } catch (e) {
      debugPrint('Otomatik ilerleme kaydetme hatası: $e');
    }
  }

  void _startAutoSaveTimer() {
    _autoSaveTimer?.cancel();
    if (_isLive || widget.mediaId == null || widget.mediaId!.isEmpty) return;

    _autoSaveTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) {
        _saveProgress();
      }
    });
  }

  List<double> _buildSaturationMatrix(double saturation) {
    const double lumR = 0.2126;
    const double lumG = 0.7152;
    const double lumB = 0.0722;

    final double invSat = 1.0 - saturation;
    final double r = invSat * lumR;
    final double g = invSat * lumG;
    final double b = invSat * lumB;

    return <double>[
      r + saturation, g,              b,              0, 0,
      r,              g + saturation, b,              0, 0,
      r,              g,              b + saturation, 0, 0,
      0,              0,              0,              1, 0,
    ];
  }

  @override
  void dispose() {
    _bufferMonitorTimer?.cancel();
    _autoSaveTimer?.cancel();
    _statusCheckTimer?.cancel();
    if (!_isLive) {
      _saveProgress();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool applySaturation = (widget.saturation - 1.0).abs() > 0.001;

    final Widget videoSurface = Media3VideoView(
      controller: widget.controller,
      accentColor: widget.accentColor,
      showBufferingIndicator: true,
    );

    return ColoredBox(
      color: Colors.black,
      child: applySaturation
          ? ColorFiltered(
              colorFilter: ColorFilter.matrix(_buildSaturationMatrix(widget.saturation)),
              child: videoSurface,
            )
          : videoSurface,
    );
  }
}