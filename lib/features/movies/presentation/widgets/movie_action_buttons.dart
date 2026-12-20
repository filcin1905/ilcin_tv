// lib/features/movies/presentation/widgets/movie_action_buttons.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';
import 'package:ilcin_tv/core/utils/device_service.dart';
import 'package:ilcin_tv/features/auth/providers/active_profile_provider.dart';
import 'package:ilcin_tv/features/downloads/presentation/controllers/download_notifier.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';

class MovieActionButtons extends ConsumerWidget {
  final String mediaId;
  final String streamId;
  final MediaType mediaType;
  final String title;
  final String posterUrl;
  final Color accentColor;
  final double watchProgress;
  final String containerExtension;
  final String? quality;    // <--- Kalite bilgisi eklendi (örn: "1080p")
  final String? duration;   // <--- Süre bilgisi eklendi (örn: "120 dk")
  final String? fileSize;   // <--- Dosya boyutu eklendi (örn: "1.2 GB")
  final VoidCallback onWatchPressed;

  const MovieActionButtons({
    super.key,
    required this.mediaId,
    required this.streamId,
    required this.mediaType,
    required this.title,
    required this.posterUrl,
    required this.accentColor,
    this.watchProgress = 0.0,
    this.containerExtension = 'mp4',
    this.quality,
    this.duration,
    this.fileSize,
    required this.onWatchPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadState = ref.watch(downloadProvider(mediaId));
    final downloadNotifier = ref.read(downloadProvider(mediaId).notifier);
    
    final activeProfileAsync = ref.watch(activeProfileStreamProvider);
    final profile = activeProfileAsync.value;
    final profileId = profile?.id.toString() ?? 'default';

    // --- İZLE BUTONU İLERLEME MANTIĞI ---
    final bool isCompleted = watchProgress >= 0.98;
    final bool hasProgress = watchProgress > 0.0 && !isCompleted;
    
    final String watchButtonText;
    final IconData watchButtonIcon;

    if (isCompleted) {
      watchButtonText = "Tekrar İzle";
      watchButtonIcon = Icons.replay_rounded;
    } else if (hasProgress) {
      watchButtonText = "Devam Et";
      watchButtonIcon = Icons.play_arrow_rounded;
    } else {
      watchButtonText = "İzle";
      watchButtonIcon = Icons.play_arrow_rounded;
    }

    final double fillFactor = isCompleted ? 1.0 : (hasProgress ? watchProgress.clamp(0.0, 1.0) : 0.0);
    final bool showFill = fillFactor > 0.0;

    // --- İNDİR BUTONU İLERLEME MANTIĞI ---
    final bool isDlDownloading = downloadState.isDownloading;
    final bool isDlCompleted = downloadState.isCompleted;
    final double dlProgress = downloadState.progress.clamp(0.0, 1.0);

    final double dlFillFactor = isDlCompleted ? 1.0 : (isDlDownloading ? dlProgress : 0.0);
    final bool showDlFill = dlFillFactor > 0.0;

    final String dlButtonText;
    final IconData dlButtonIcon;

    if (isDlCompleted) {
      dlButtonText = "İndirildi";
      dlButtonIcon = Icons.download_done_rounded;
    } else if (isDlDownloading) {
      dlButtonText = "İndiriliyor %${(dlProgress * 100).toInt()}";
      dlButtonIcon = Icons.downloading_rounded;
    } else {
      dlButtonText = "İndir";
      dlButtonIcon = Icons.download_rounded;
    }

    return Row(
      children: [
        // 1. İzle / Devam Et Butonu
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 150, maxWidth: 175),
          child: AppFocusBorder(
            borderRadius: BorderRadius.circular(8),
            backgroundColor: const Color(0xFF1D212C),
            focusedBackgroundColor: const Color(0xFF2C3141),
            borderColor: const Color(0xFF2C3141),
            focusedBorderColor: accentColor,
            focusedBorderWidth: 2.5,
            autofocus: DeviceService.isTV,
            onTap: onWatchPressed,
            child: SizedBox(
              height: 42,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    if (showFill)
                      Positioned.fill(
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: fillFactor,
                          child: Container(
                            color: accentColor.withValues(alpha: isCompleted ? 0.15 : 0.35),
                          ),
                        ),
                      ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(watchButtonIcon, color: Colors.white, size: 24),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                watchButtonText,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 2. İndir Butonu (Sadece Mobil/Tablet cihazlarda ve Live değilse)
        if (!DeviceService.isTV && mediaType != MediaType.live) ...[
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 130, maxWidth: 165),
            child: AppFocusBorder(
              borderRadius: BorderRadius.circular(8),
              backgroundColor: const Color(0xFF1D212C),
              focusedBackgroundColor: const Color(0xFF2C3141),
              borderColor: const Color(0xFF2C3141),
              focusedBorderColor: accentColor,
              focusedBorderWidth: 2.5,
              onTap: isDlDownloading || isDlCompleted
                  ? () {} 
                  : () {
                      if (profile == null || profile.url.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Aktif profil bulunamadı!')),
                        );
                        return;
                      }

                      downloadNotifier.startDownload(
                        mediaId: mediaId,
                        streamId: streamId,
                        title: title,
                        posterUrl: posterUrl,
                        profileId: profileId,
                        mediaType: mediaType,
                        serverUrl: profile.url,
                        username: profile.username ?? '',
                        password: profile.password ?? '',
                        containerExtension: containerExtension,
                        quality: quality,
                        duration: duration,
                        fileSize: fileSize,
                      );
                    },
              child: SizedBox(
                height: 42,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    children: [
                      if (showDlFill)
                        Positioned.fill(
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: dlFillFactor,
                            child: Container(
                              color: accentColor.withValues(alpha: isDlCompleted ? 0.15 : 0.35),
                            ),
                          ),
                        ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                dlButtonIcon, 
                                color: isDlCompleted ? Colors.greenAccent : Colors.white, 
                                size: 20
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  dlButtonText,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isDlCompleted ? Colors.greenAccent : Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}