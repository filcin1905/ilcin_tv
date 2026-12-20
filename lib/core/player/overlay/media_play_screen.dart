// lib/core/player/presentation/media_play_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import 'package:ilcin_tv/core/network/api_client.dart';
import 'package:ilcin_tv/core/player/presentation/custom_video_player.dart';
import 'package:ilcin_tv/core/providers/media_interaction_provider.dart';
import '../domain/media_type.enum.dart';
import '../media3/media3_controller.dart';
import '../overlay/widgets/player_top_bar.dart';
import '../overlay/widgets/player_center.dart';
import '../overlay/widgets/player_bottom_bar.dart';
import '../controls/video_ratio.dart';

class MediaPlayScreen extends ConsumerStatefulWidget {
  final String? videoUrl;
  final String title;
  final String posterUrl;
  final String? localPosterPath;
  final String? quality;
  final String? duration;
  final String? mediaId;
  final String? seriesId;
  final Map<String, dynamic>? seriesData;
  final MediaType mediaType;
  final int? seasonNumber;
  final int? episodeNumber;
  final Color accentColor;
  final VoidCallback? onClose;
  final VideoRatio? initialRatio;
  final Media3Controller? controller;

  const MediaPlayScreen({
    super.key,
    this.videoUrl,
    required this.title,
    required this.posterUrl,
    this.localPosterPath,
    this.quality,
    this.duration,
    this.mediaId,
    this.seriesId,
    this.seriesData,
    required this.mediaType,
    this.seasonNumber,
    this.episodeNumber,
    required this.accentColor,
    this.onClose,
    this.initialRatio,
    this.controller,
  });

  @override
  ConsumerState<MediaPlayScreen> createState() => _MediaPlayScreenState();
}

class _MediaPlayScreenState extends ConsumerState<MediaPlayScreen> {
  late Media3Controller _mediaController;
  bool _isExternalPlayer = false;

  bool _showOverlay = true;
  Timer? _hideTimer;

  // Canlı yayın buffer / donma izleme değişkenleri
  Timer? _liveHealthTimer;
  int _bufferingSeconds = 0;
  int _stalledPositionSeconds = 0;
  Duration? _lastObservedPosition;
  DateTime? _lastReconnectAttempt;
  bool _isReconnectingLive = false;
  int _streamEpoch = 0;

  late final FocusScopeNode _overlayFocusScopeNode;

  late VideoRatio _currentRatio;
  double _currentBrightness = 0.5;
  double _originalBrightness = 0.5;
  double _currentVolume = 100.0;
  double _currentSpeed = 1.0;

  late int? _currentSeasonNumber;
  late int? _currentEpisodeNumber;
  late String? _currentMediaId;
  late String? _currentVideoUrl;
  late String _currentTitle;

  late Map<String, dynamic> _resolvedSeriesData;

  bool get _isLive => widget.mediaType == MediaType.live;

  @override
  void initState() {
    super.initState();

    _currentSeasonNumber = widget.seasonNumber;
    _currentEpisodeNumber = widget.episodeNumber;
    _currentMediaId = widget.mediaId;
    _currentVideoUrl = widget.videoUrl;
    _currentTitle = widget.title;
    _currentRatio = widget.initialRatio ?? VideoRatio.fill;

    if (widget.controller != null) {
      _mediaController = widget.controller!;
      _isExternalPlayer = true;
      _mediaController.setResizeMode(_currentRatio);
    } else {
      _mediaController = Media3Controller();
      _openCurrentStream();
    }

    _overlayFocusScopeNode = FocusScopeNode(debugLabel: 'OverlayFocusScope');

    _resolvedSeriesData = widget.seriesData ?? {};

    if ((!_resolvedSeriesData.containsKey('seasons') ||
            (_resolvedSeriesData['seasons'] as List? ?? []).isEmpty) &&
        (widget.seriesId != null && widget.seriesId!.isNotEmpty)) {
      _fetchFullSeriesDetails(widget.seriesId!);
    }

    _initBrightness();
    _startHideTimer();
    _startLiveHealthMonitor();
  }

  Future<void> _openCurrentStream() async {
    final url = _currentVideoUrl ?? '';
    if (url.isEmpty) return;

    await _mediaController.setResizeMode(_currentRatio);
    await _mediaController.open(url);
    if (!_isLive) {
      await _mediaController.setPlaybackSpeed(_currentSpeed);
    }
    await _mediaController.refreshTracks();
  }

  void _startLiveHealthMonitor() {
    _liveHealthTimer?.cancel();
    if (!_isLive) return;

    _liveHealthTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isLive || _isReconnectingLive) return;

      final ctrl = _mediaController;
      if (!ctrl.isInitialized) return;

      if (ctrl.isBuffering) {
        _bufferingSeconds++;
      } else {
        _bufferingSeconds = 0;
      }

      if (ctrl.isPlaying && !ctrl.isBuffering) {
        final currentPos = ctrl.position;
        if (_lastObservedPosition != null &&
            (currentPos - _lastObservedPosition!).abs() < const Duration(milliseconds: 250)) {
          _stalledPositionSeconds++;
        } else {
          _stalledPositionSeconds = 0;
          _lastObservedPosition = currentPos;
        }
      } else {
        _stalledPositionSeconds = 0;
        _lastObservedPosition = ctrl.position;
      }

      final bool longBuffer = _bufferingSeconds >= 9;
      final bool positionFrozen = _stalledPositionSeconds >= 7;

      if ((longBuffer || positionFrozen) && !_isReconnectingLive) {
        _reconnectLiveStream(
          reason: longBuffer
              ? 'Uzun süreli buffer ($_bufferingSeconds sn)'
              : 'Pozisyon ilerlemiyor ($_stalledPositionSeconds sn)',
        );
      }
    });
  }

  Future<void> _reconnectLiveStream({required String reason}) async {
    if (!_isLive || _isReconnectingLive || !mounted) return;

    final now = DateTime.now();
    if (_lastReconnectAttempt != null &&
        now.difference(_lastReconnectAttempt!) < const Duration(seconds: 12)) {
      return;
    }

    final targetUrl = _currentVideoUrl ?? widget.videoUrl ?? '';
    if (targetUrl.isEmpty) return;

    _isReconnectingLive = true;
    _lastReconnectAttempt = now;
    _bufferingSeconds = 0;
    _stalledPositionSeconds = 0;
    _lastObservedPosition = null;

    debugPrint('🔄 [CANLI YAYIN YENİDEN BAĞLANIYOR] Sebep: $reason | URL:$targetUrl');

    try {
      _streamEpoch++;
      if (mounted) {
        setState(() {});
      }

      await _mediaController.open(targetUrl);
      await _mediaController.setVolume(_currentVolume / 100.0);
      await _mediaController.setResizeMode(_currentRatio);
      await _mediaController.play();
      await _mediaController.refreshTracks();
    } catch (e) {
      debugPrint('Canlı yayın yeniden bağlanma hatası: $e');
    } finally {
      if (mounted) {
        _isReconnectingLive = false;
        setState(() {});
      } else {
        _isReconnectingLive = false;
      }
    }
  }

  Future<void> _fetchFullSeriesDetails(String sId) async {
    try {
      final isar = DatabaseService.db;
      final activeProfile = await isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .build()
          .findFirst();

      if (activeProfile != null) {
        final apiClient = ApiClient();
        final detailResult = await apiClient.fetchSeriesInfo(
          serverUrl: activeProfile.url,
          username: activeProfile.username ?? '',
          password: activeProfile.password ?? '',
          seriesId: sId,
        );

        if (detailResult != null && mounted) {
          setState(() {
            _resolvedSeriesData = {..._resolvedSeriesData, ...detailResult};
          });
        }
      }
    } catch (e) {
      debugPrint('MediaPlayScreen otomatik dizi detay çekme hatası: $e');
    }
  }

  Future<void> _initBrightness() async {
    try {
      final brightness = await ScreenBrightness().application;
      if (mounted) {
        setState(() {
          _originalBrightness = brightness;
          _currentBrightness = brightness;
        });
      }
    } catch (e) {
      debugPrint('Parlaklık okunamadı: $e');
    }
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 8), () {
      if (mounted && _showOverlay) {
        setState(() {
          _showOverlay = false;
        });
        _overlayFocusScopeNode.unfocus();
      }
    });
  }

  void _handleUserInteraction() {
    if (!_showOverlay) {
      setState(() {
        _showOverlay = true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _overlayFocusScopeNode.requestFocus();
        }
      });
    }
    _startHideTimer();
  }

  void _handleClose() {
    _liveHealthTimer?.cancel();
    if (!_isExternalPlayer) {
      try {
        _mediaController.pause();
      } catch (e) {
        debugPrint('Oynatıcı durdurma hatası: $e');
      }
    }

    if (mounted) {
      if (widget.seriesId != null) {
        ref.invalidate(mediaInteractionProvider((widget.seriesId!, widget.mediaType)));
      }
      if (_currentMediaId != null) {
        ref.invalidate(mediaInteractionProvider((_currentMediaId!, widget.mediaType)));
      }
    }

    if (widget.onClose != null) {
      widget.onClose!();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _liveHealthTimer?.cancel();
    _hideTimer?.cancel();
    _overlayFocusScopeNode.dispose();

    try {
      ScreenBrightness().setApplicationScreenBrightness(_originalBrightness);
    } catch (e) {
      debugPrint('Parlaklık sıfırlanamadı: $e');
    }

    if (!_isExternalPlayer) {
      try {
        _mediaController.dispose();
      } catch (e) {
        debugPrint('Oynatıcı kapatma hatası: $e');
      }
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent) {
            final key = event.logicalKey;

            const okKeys = [
              LogicalKeyboardKey.select,
              LogicalKeyboardKey.enter,
              LogicalKeyboardKey.numpadEnter,
              LogicalKeyboardKey.space,
              LogicalKeyboardKey.gameButtonA,
            ];

            if (okKeys.contains(key) ||
                key == LogicalKeyboardKey.arrowUp ||
                key == LogicalKeyboardKey.arrowDown ||
                key == LogicalKeyboardKey.arrowLeft ||
                key == LogicalKeyboardKey.arrowRight) {
              if (!_showOverlay) {
                setState(() {
                  _showOverlay = true;
                });
                _startHideTimer();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    _overlayFocusScopeNode.requestFocus();
                  }
                });
                return KeyEventResult.handled;
              }
            }
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleUserInteraction,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: CustomVideoPlayer(
                  key: ValueKey(
                    '${_currentMediaId ?? ''}_${_currentVideoUrl ?? ''}_$_streamEpoch',
                  ),
                  currentRatio: _currentRatio,
                  controller: _mediaController,
                  accentColor: widget.accentColor,
                  mediaId: _currentMediaId,
                  seriesId: widget.seriesId,
                  title: _currentTitle,
                  posterUrl: widget.posterUrl,
                  localPosterPath: widget.localPosterPath,
                  quality: widget.quality,
                  duration: widget.duration,
                  mediaType: widget.mediaType,
                  seasonNumber: _currentSeasonNumber,
                  episodeNumber: _currentEpisodeNumber,
                  onStreamStalled: () => _reconnectLiveStream(
                    reason: 'CustomVideoPlayer takılma bildirimi',
                  ),
                  onSyncToLive: () => _reconnectLiveStream(
                    reason: 'Canlıya senkron isteği',
                  ),
                ),
              ),

              if (_showOverlay) ...[
                FocusScope(
                  node: _overlayFocusScopeNode,
                  autofocus: true,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: PlayerTopBar(
                          title: _currentTitle,
                          controller: _mediaController,
                          accentColor: widget.accentColor,
                          onBackPressed: _handleClose,
                          onInteraction: _handleUserInteraction,
                        ),
                      ),

                      Positioned.fill(
                        child: ListenableBuilder(
                          listenable: _mediaController,
                          builder: (context, child) {
                            final isBuffering =
                                _mediaController.isBuffering || _isReconnectingLive;
                            final isPlaying = _mediaController.isPlaying;

                            return PlayerCenter(
                              isLive: _isLive,
                              isPlaying: isPlaying,
                              isBuffering: isBuffering,
                              accentColor: widget.accentColor,
                              brightness: _currentBrightness,
                              volume: _currentVolume,
                              onBrightnessChanged: (val) async {
                                setState(() => _currentBrightness = val);
                                _handleUserInteraction();
                                try {
                                  await ScreenBrightness().setApplicationScreenBrightness(val);
                                } catch (e) {
                                  debugPrint('Parlaklık değiştirilemedi: $e');
                                }
                              },
                              onVolumeChanged: (val) {
                                setState(() => _currentVolume = val);
                                _handleUserInteraction();
                                _mediaController.setVolume(val / 100.0);
                              },
                              onPlayPauseToggle: () {
                                _handleUserInteraction();
                                _mediaController.togglePlayPause();
                              },
                              onRewind: () async {
                                _handleUserInteraction();
                                if (!_isLive) {
                                  final target =
                                      _mediaController.position - const Duration(seconds: 10);
                                  await _mediaController.seekTo(target);
                                }
                              },
                              onForward: () async {
                                _handleUserInteraction();
                                if (!_isLive) {
                                  final target =
                                      _mediaController.position + const Duration(seconds: 10);
                                  await _mediaController.seekTo(target);
                                }
                              },
                              onInteraction: _handleUserInteraction,
                            );
                          },
                        ),
                      ),

                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: PlayerBottomBar(
                          controller: _mediaController,
                          isLive: _isLive,
                          accentColor: widget.accentColor,
                          mediaType: widget.mediaType,
                          seriesData: _resolvedSeriesData,
                          seriesId: widget.seriesId,
                          mediaId: _currentMediaId,
                          currentSeasonNumber: _currentSeasonNumber,
                          currentEpisodeNumber: _currentEpisodeNumber,
                          onEpisodeChanged: (newSeason, newEpId, newUrl, newTitle) async {
                            _handleUserInteraction();

                            debugPrint('🎬 [BÖLÜM DEĞİŞTİRME TETİKLENDİ] Yeni URL: $newUrl');

                            if (newUrl.isEmpty) {
                              debugPrint('⚠️ Yeni bölüm URL\'i boş!');
                              return;
                            }

                            try {
                              await _mediaController.pause();
                            } catch (e) {
                              debugPrint('Oynatıcı durdurma hatası: $e');
                            }

                            int? foundEpisodeNumber;
                            try {
                              final episodesMap = _resolvedSeriesData['episodes'];
                              if (episodesMap is Map) {
                                final seasonList = episodesMap[newSeason.toString()];
                                if (seasonList is List) {
                                  for (var ep in seasonList) {
                                    if (ep is Map) {
                                      final id = ep['id']?.toString() ?? ep['episode_id']?.toString() ?? '';
                                      if (id == newEpId) {
                                        foundEpisodeNumber = int.tryParse(ep['episode_num']?.toString() ?? '');
                                        break;
                                      }
                                    }
                                  }
                                }
                              }
                            } catch (e) {
                              debugPrint('Bölüm numarası çözümlenirken hata: $e');
                            }

                            setState(() {
                              _currentSeasonNumber = newSeason;
                              _currentMediaId = newEpId;
                              if (foundEpisodeNumber != null) {
                                _currentEpisodeNumber = foundEpisodeNumber;
                              }
                              _currentTitle = newTitle;
                              _currentVideoUrl = newUrl;
                              _bufferingSeconds = 0;
                              _stalledPositionSeconds = 0;
                              _lastObservedPosition = null;
                            });

                            if (mounted) {
                              if (widget.seriesId != null) {
                                ref.invalidate(mediaInteractionProvider((widget.seriesId!, widget.mediaType)));
                              }
                              if (_currentMediaId != null) {
                                ref.invalidate(mediaInteractionProvider((_currentMediaId!, widget.mediaType)));
                              }
                            }

                            await Future.delayed(const Duration(milliseconds: 100));

                            await _mediaController.open(newUrl);
                            await _mediaController.setResizeMode(_currentRatio);
                            if (!_isLive) {
                              await _mediaController.setPlaybackSpeed(_currentSpeed);
                            }
                            await _mediaController.refreshTracks();
                            if (mounted) {
                              await _mediaController.play();
                              setState(() {});
                            }
                          },
                          currentRatio: _currentRatio,
                          onRatioChanged: (newRatio) {
                            setState(() => _currentRatio = newRatio);
                            _mediaController.setResizeMode(newRatio);
                            _handleUserInteraction();
                          },
                          currentSpeed: _currentSpeed,
                          onSpeedChanged: (newSpeed) {
                            setState(() => _currentSpeed = newSpeed);
                            _handleUserInteraction();
                            if (!_isLive) {
                              _mediaController.setPlaybackSpeed(newSpeed);
                            }
                          },
                          onInteraction: _handleUserInteraction,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}