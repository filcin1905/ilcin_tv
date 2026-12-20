// core/player/overlay/widgets/player_bottom_bar.dart

import 'package:flutter/material.dart';
import '../../../utils/device_service.dart';
import '../../controls/pip_button.dart';
import '../../controls/player_episode_controls.dart';
import '../../controls/player_speed_button.dart';
import '../../controls/seek_bar.dart';
import '../../controls/video_ratio.dart';
import '../../domain/media_type.enum.dart';
import '../../media3/media3_controller.dart';

class PlayerBottomBar extends StatelessWidget {
  final Media3Controller controller;
  final bool isLive;
  final Color accentColor;
  final MediaType mediaType;

  // Dizi ve medya verileri
  final Map<String, dynamic>? seriesData;
  final String? seriesId;
  final String? mediaId;
  final int? currentSeasonNumber;
  final int? currentEpisodeNumber;
  final Function(
    int seasonNumber,
    String episodeId,
    String videoUrl,
    String episodeTitle,
  )? onEpisodeChanged;

  // Ratio ve Speed yönetimi
  final VideoRatio currentRatio;
  final ValueChanged<VideoRatio> onRatioChanged;
  final double currentSpeed;
  final ValueChanged<double> onSpeedChanged;
  final VoidCallback? onInteraction;

  const PlayerBottomBar({
    super.key,
    required this.controller,
    required this.isLive,
    required this.accentColor,
    required this.mediaType,
    this.seriesData,
    this.seriesId,
    this.mediaId,
    this.currentSeasonNumber,
    this.currentEpisodeNumber,
    this.onEpisodeChanged,
    this.currentRatio = VideoRatio.fill,
    required this.onRatioChanged,
    required this.currentSpeed,
    required this.onSpeedChanged,
    this.onInteraction,
  });

  @override
  Widget build(BuildContext context) {
    final isTv = DeviceService.isTV;
    final isSeries = mediaType == MediaType.series;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withValues(alpha: 0.8),
            Colors.black.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: SafeArea(
        left: false,
        right: false,
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. ÜST SATIR: Seekbar
            if (!isLive) ...[
              PlayerSeekbar(
                controller: controller,
                accentColor: accentColor,
                onInteraction: onInteraction,
              ),
              const SizedBox(height: 6),
            ],

            // 2. ALT SATIR: Sol, Orta ve Sağ Alan
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Sol Taraf
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLive) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.fiber_manual_record, color: Colors.white, size: 8),
                            SizedBox(width: 4),
                            Text(
                              'CANLI',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (!isLive) ...[
                      PlayerSpeedButton(
                        currentSpeed: currentSpeed,
                        onSpeedChanged: onSpeedChanged,
                        accentColor: accentColor,
                      ),
                    ],
                  ],
                ),

                // Orta Kısım: Dizi Bölüm Butonları
                if (isSeries) ...[
                  PlayerEpisodeControls(
                    accentColor: accentColor,
                    seriesData: seriesData ??
                        (seriesId != null
                            ? {'series_id': seriesId}
                            : {'series_id': mediaId ?? ''}),
                    currentSeasonNumber: currentSeasonNumber ?? 1,
                    currentEpisodeNumber: currentEpisodeNumber ?? 1,
                    onEpisodeChanged: onEpisodeChanged ?? (s, id, url, title) {},
                    onInteraction: onInteraction,
                  ),
                ] else ...[
                  const SizedBox.shrink(),
                ],

                // Sağ Taraf
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VideoRatioButton(
                      currentRatio: currentRatio,
                      onRatioChanged: (newRatio) {
                        onRatioChanged(newRatio);
                        onInteraction?.call();
                      },
                      accentColor: accentColor,
                      onInteraction: onInteraction,
                    ),
                    if (!isTv) ...[
                      const SizedBox(width: 8),
                      PipButton(
                        accentColor: accentColor,
                        onInteraction: onInteraction,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}