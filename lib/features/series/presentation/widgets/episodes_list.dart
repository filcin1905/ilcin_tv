
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';
import 'package:ilcin_tv/core/utils/device_service.dart';
import 'package:ilcin_tv/core/providers/media_interaction_provider.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/features/downloads/presentation/controllers/download_notifier.dart';

class EpisodesList extends ConsumerStatefulWidget {
  final List<dynamic> episodes;
  final Color accentColor;
  final int selectedSeasonIndex;
  final Function(dynamic episode) onEpisodeTap;
  final Function(dynamic episode)? onDownloadTap;
  final Function(BuildContext context)? onEnsureVisible;

  /// Ekranın yönettiği FocusNode listesi.
  final List<FocusNode> focusNodes;

  /// İlk bölümden yukarı çıkıldığında odaklanılacak düğüm.
  final FocusNode? watchFocusNode;

  const EpisodesList({
    super.key,
    required this.episodes,
    required this.accentColor,
    required this.selectedSeasonIndex,
    required this.onEpisodeTap,
    required this.focusNodes,
    this.watchFocusNode,
    this.onDownloadTap,
    this.onEnsureVisible,
  });

  @override
  ConsumerState<EpisodesList> createState() => _EpisodesListState();
}

class _EpisodesListState extends ConsumerState<EpisodesList> {
  final Map<int, BuildContext> _itemContexts = {};

  @override
  void didUpdateWidget(covariant EpisodesList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _itemContexts.clear();
  }

  void _focusEpisode(int index) {
    if (index < 0 || index >= widget.focusNodes.length) return;

    widget.focusNodes[index].requestFocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final itemContext = _itemContexts[index];
      if (itemContext == null || !itemContext.mounted) return;

      Scrollable.ensureVisible(
        itemContext,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        alignment: 0.5,
      );
    });
  }

  KeyEventResult _handleEpisodeKey(
    int index,
    KeyEvent event,
  ) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        if (index > 0) {
          _focusEpisode(index - 1);
        } else {
          widget.watchFocusNode?.requestFocus();
        }
        return KeyEventResult.handled;

      case LogicalKeyboardKey.arrowDown:
        if (index + 1 < widget.focusNodes.length) {
          _focusEpisode(index + 1);
        }
        return KeyEventResult.handled;

      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.arrowRight:
        // Tek sütunlu bölüm listesinde yatay gezinme yok.
        return KeyEventResult.handled;

      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.episodes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'Bu sezona ait bölüm bulunamadı.',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.episodes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final episode = widget.episodes[index];
        final episodeNum =
            episode['episode_num']?.toString() ?? '${index + 1}';
        final title = episode['title'] ?? '$episodeNum. Bölüm';

        final coverUrl =
            episode['cover']?.toString() ??
            episode['cover_url']?.toString() ??
            episode['info']?['movie_image']?.toString() ??
            episode['info']?['cover']?.toString() ??
            '';

        final duration =
            episode['info']?['duration'] ?? episode['duration'] ?? '';
        final plot = episode['info']?['plot'] ?? episode['plot'] ?? '';

        final episodeId =
            episode['id']?.toString() ??
            episode['episode_id']?.toString() ??
            episode['stream_id']?.toString() ??
            '';

        const double leftWidth = 175.0;

        return Builder(
          builder: (itemContext) {
            _itemContexts[index] = itemContext;

            return Consumer(
              builder: (context, ref, child) {
                final interaction = ref.watch(
                  mediaInteractionProvider((episodeId, MediaType.series)),
                );
                final watchProgress = interaction.watchProgress;
                final isWatchCompleted = watchProgress >= 0.95;

                final downloadState = ref.watch(downloadProvider(episodeId));
                final isDownloading = downloadState.isDownloading;
                final isDownloadCompleted =
                    downloadState.isCompleted ||
                    downloadState.progress >= 1.0;
                final downloadProgress = downloadState.progress;

                final focusNode = index < widget.focusNodes.length
                    ? widget.focusNodes[index]
                    : null;

                return Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  onKeyEvent: (_, event) =>
                      _handleEpisodeKey(index, event),
                  child: AppFocusBorder(
                    key: ValueKey('series-episode-$episodeId'),
                    focusNode: focusNode,
                    borderRadius: BorderRadius.circular(12),
                    backgroundColor: Colors.transparent,
                    focusedBackgroundColor: Colors.transparent,
                    borderColor:
                        const Color(0xFF2C3141).withValues(alpha: 0.6),
                    focusedBorderColor: widget.accentColor,
                    focusedBorderWidth: 2,
                    onTap: () => widget.onEpisodeTap(episode),
                    child: Container(
                      height: 122,
                      decoration: BoxDecoration(
                        color: const Color(0xFF14161D)
                            .withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          children: [
                            if (isDownloading && downloadProgress > 0.0)
                              Positioned.fill(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: downloadProgress
                                        .clamp(0.0, 1.0),
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: widget.accentColor
                                            .withValues(alpha: 0.35),
                                        borderRadius:
                                            const BorderRadius.horizontal(
                                          left: Radius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (!isDownloading && watchProgress > 0.0)
                              Positioned.fill(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor:
                                        (isWatchCompleted
                                                ? 1.0
                                                : watchProgress)
                                            .clamp(0.0, 1.0),
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: widget.accentColor
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.horizontal(
                                          left: const Radius.circular(12),
                                          right: isWatchCompleted
                                              ? const Radius.circular(12)
                                              : Radius.zero,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      width: leftWidth,
                                      height: 98,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          coverUrl.isNotEmpty
                                              ? Image.network(
                                                  coverUrl,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) =>
                                                      Container(
                                                    color: const Color(
                                                        0xFF2C3141),
                                                  ),
                                                )
                                              : Container(
                                                  color:
                                                      const Color(0xFF2C3141),
                                                ),
                                          Center(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: Colors.black
                                                    .withValues(alpha: 0.6),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.play_arrow_rounded,
                                                color: Colors.white,
                                                size: 20,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: SizedBox(
                                      height: 98,
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Text(
                                              '$episodeNum. $title',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              plot.toString().isNotEmpty
                                                  ? plot.toString()
                                                  : 'Açıklama bulunmuyor.',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color:
                                                    plot.toString().isNotEmpty
                                                        ? Colors.white60
                                                        : Colors.white38,
                                                fontSize: 11,
                                                height: 1.3,
                                              ),
                                            ),
                                            const Spacer(),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.access_time_rounded,
                                                  color: Colors.white54,
                                                  size: 12,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  duration.toString().isNotEmpty
                                                      ? duration.toString()
                                                      : 'Süre bilinmiyor',
                                                  style: const TextStyle(
                                                    color: Colors.white54,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (!DeviceService.isTV) ...[
                                    const SizedBox(width: 8),
                                    Center(
                                      child: Material(
                                        color: const Color(0xFF191D28)
                                            .withValues(alpha: 0.7),
                                        borderRadius: BorderRadius.circular(8),
                                        child: InkWell(
                                          onTap: isDownloading ||
                                                  isDownloadCompleted
                                              ? () {}
                                              : () {
                                                  widget.onDownloadTap
                                                      ?.call(episode);
                                                },
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Padding(
                                            padding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 8,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  isDownloadCompleted
                                                      ? Icons
                                                          .download_done_rounded
                                                      : isDownloading
                                                          ? Icons
                                                              .downloading_rounded
                                                          : Icons
                                                              .download_rounded,
                                                  color: isDownloadCompleted
                                                      ? Colors.greenAccent
                                                      : Colors.white,
                                                  size: 20,
                                                ),
                                                if (isDownloading) ...[
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    '%${(downloadProgress * 100).toInt()}',
                                                    style: TextStyle(
                                                      color:
                                                          widget.accentColor,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
