
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/core/providers/media_interaction_provider.dart';
import 'package:ilcin_tv/features/auth/providers/active_profile_provider.dart';
import 'package:ilcin_tv/features/downloads/presentation/controllers/download_notifier.dart';

import '../providers/series_detail_provider.dart';
import '../controllers/series_playback_controller.dart';
import '../widgets/series_backdrop.dart';
import '../widgets/series_poster.dart';
import '../widgets/series_metadata_panel.dart';
import '../widgets/series_action_buttons.dart';
import '../widgets/episodes_list.dart';
import '../widgets/series_detail_top_bar.dart';

class SeriesDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> series;
  final Color accentColor;

  const SeriesDetailScreen({
    super.key,
    required this.series,
    required this.accentColor,
  });

  @override
  ConsumerState<SeriesDetailScreen> createState() =>
      _SeriesDetailScreenState();
}

class _SeriesDetailScreenState
    extends ConsumerState<SeriesDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  Timer? _ensureVisibleTimer;

  bool _hasAutoSelectedFirstNonEmptySeason = false;

  final FocusNode _watchFocusNode =
      FocusNode(debugLabel: 'series-watch');

  final FocusNode _seasonFocusNode =
      FocusNode(debugLabel: 'series-season');

  final List<FocusNode> _episodeFocusNodes = [];

  final FocusNode _backFocusNode =
      FocusNode(debugLabel: 'series-top-back');

  final FocusNode _favoriteFocusNode =
      FocusNode(debugLabel: 'series-top-favorite');

  void _syncEpisodeFocusNodes(int count) {
    while (_episodeFocusNodes.length < count) {
      final index = _episodeFocusNodes.length;

      _episodeFocusNodes.add(
        FocusNode(debugLabel: 'series-episode-$index'),
      );
    }

    while (_episodeFocusNodes.length > count) {
      _episodeFocusNodes.removeLast().dispose();
    }
  }

  @override
  void dispose() {
    _ensureVisibleTimer?.cancel();
    _scrollController.dispose();

    _watchFocusNode.dispose();
    _seasonFocusNode.dispose();
    _backFocusNode.dispose();
    _favoriteFocusNode.dispose();

    for (final node in _episodeFocusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  void _ensureVisible(BuildContext context) {
    _ensureVisibleTimer?.cancel();

    _ensureVisibleTimer = Timer(
      const Duration(milliseconds: 35),
      () {
        if (!mounted || !context.mounted) return;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !context.mounted) return;

          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            alignment: 0.35,
          );
        });
      },
    );
  }

  void _resetScrollToTop() {
    _ensureVisibleTimer?.cancel();

    if (!_scrollController.hasClients) return;

    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final seriesAsync =
        ref.watch(seriesDetailProvider(widget.series));

    final mediaId = widget.series['series_id']?.toString() ??
        widget.series['id']?.toString() ??
        '';

    final interactionState = ref.watch(
      mediaInteractionProvider((mediaId, MediaType.series)),
    );

    final selectedSeasonIdx =
        ref.watch(selectedSeasonIndexProvider);

    final currentEpisodes =
        ref.watch(currentEpisodesProvider(widget.series));

    _syncEpisodeFocusNodes(currentEpisodes.length);

    final watchInfo =
        ref.watch(seriesWatchInfoProvider(widget.series));

    final detailedData =
        seriesAsync.valueOrNull ?? widget.series;

    final initialInfo = detailedData['info'] is Map
        ? detailedData['info'] as Map<String, dynamic>
        : detailedData;

    final rawSeasons = detailedData['seasons'] is List
        ? detailedData['seasons'] as List
        : (initialInfo['seasons'] is List
            ? initialInfo['seasons'] as List
            : []);

    final activeSeasons = rawSeasons.where((season) {
      if (season is! Map) return false;

      final sNum = season['season_number']?.toString() ??
          season['episode_season']?.toString() ??
          '';

      final name =
          (season['name'] ?? season['title'] ?? '')
              .toString()
              .toLowerCase()
              .trim();

      if (sNum == '0' ||
          sNum.toLowerCase() == 'specials' ||
          name.contains('özel') ||
          name.contains('special') ||
          name.contains('specials')) {
        return false;
      }

      final count =
          season['episode_count'] ?? season['episodes_count'];

      if (count != null) {
        final parsed = int.tryParse(count.toString()) ?? 1;
        if (parsed <= 0) return false;
      }

      return true;
    }).toList();

    if (!_hasAutoSelectedFirstNonEmptySeason &&
        seriesAsync.hasValue &&
        activeSeasons.isNotEmpty) {
      if (selectedSeasonIdx >= activeSeasons.length) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          ref.read(selectedSeasonIndexProvider.notifier).state = 0;
        });
      }

      _hasAutoSelectedFirstNonEmptySeason = true;
    }

    const double posterWidth = 180;
    const double posterHeight = posterWidth * 1.5;

    final initialTitle = detailedData['name'] ??
        detailedData['title'] ??
        initialInfo['name'] ??
        'İsimsiz Dizi';

    final rawPoster = detailedData['cover'] ??
        detailedData['stream_icon'] ??
        initialInfo['cover'] ??
        '';

    final posterUrl =
        rawPoster != null ? rawPoster.toString().trim() : '';

    final backdropUrl =
        _extractBackdropUrl(detailedData, initialInfo);

    final cast = detailedData['cast'] ??
        detailedData['actors'] ??
        initialInfo['actors'] ??
        initialInfo['cast'] ??
        '';

    final description = detailedData['plot'] ??
        initialInfo['plot'] ??
        initialInfo['description'] ??
        'Açıklama bulunmuyor.';

    final bool isScreenLoading =
        seriesAsync.isLoading && seriesAsync.valueOrNull == null;

    return Scaffold(
      backgroundColor: const Color(0xFF14161D),
      body: Stack(
        children: [
          SeriesBackdrop(
            backdropUrl: backdropUrl,
            posterUrl: posterUrl,
          ),
          SafeArea(
            left: false,
            right: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SeriesDetailTopBar(
                  title: initialTitle.toString(),
                  accentColor: widget.accentColor,
                  isFavorite: interactionState.isFavorite,
                  backFocusNode: _backFocusNode,
                  favoriteFocusNode: _favoriteFocusNode,
                  watchFocusNode: _watchFocusNode,
                  onFavoritePressed: () {
                    ref
                        .read(
                          mediaInteractionProvider(
                            (mediaId, MediaType.series),
                          ).notifier,
                        )
                        .toggleFavorite();
                  },
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding:
                        const EdgeInsets.fromLTRB(46, 4, 46, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: posterWidth,
                              child: SeriesPoster(
                                posterUrl: posterUrl,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: SizedBox(
                                height: posterHeight,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    SeriesMetadataPanel(
                                      data: detailedData,
                                      isLoading: false,
                                      accentColor:
                                          widget.accentColor,
                                      onShowCastModal: () {
                                        _showFullTextModal(
                                          context,
                                          'Oyuncu Kadrosu',
                                          cast.toString(),
                                        );
                                      },
                                      onShowDescriptionModal: () {
                                        _showFullTextModal(
                                          context,
                                          'İçerik Özeti',
                                          description.toString(),
                                        );
                                      },
                                    ),
                                    const Spacer(),
                                    SeriesActionButtons(
                                      accentColor:
                                          widget.accentColor,
                                      isFavorite:
                                          interactionState.isFavorite,
                                      topBarFocusNode:
                                          _favoriteFocusNode,
                                      onFocusChanged: (hasFocus) {
                                        if (hasFocus) {
                                          _resetScrollToTop();
                                        }
                                      },
                                      watchProgress:
                                          watchInfo.targetProgress,
                                      lastWatchedSeason:
                                          watchInfo.lastWatchedSeason,
                                      lastWatchedEpisode:
                                          watchInfo.lastWatchedEpisode,
                                      nextWatchSeason:
                                          watchInfo.nextWatchSeason,
                                      nextWatchEpisode:
                                          watchInfo.nextWatchEpisode,
                                      seasons: activeSeasons,
                                      selectedSeasonIndex:
                                          selectedSeasonIdx,
                                      watchFocusNode:
                                          _watchFocusNode,
                                      seasonFocusNode:
                                          activeSeasons.isNotEmpty
                                              ? _seasonFocusNode
                                              : null,
                                      firstEpisodeFocusNode:
                                          _episodeFocusNodes.isNotEmpty
                                              ? _episodeFocusNodes.first
                                              : null,
                                      onSeasonSelected: (index) {
                                        ref
                                            .read(
                                              selectedSeasonIndexProvider
                                                  .notifier,
                                            )
                                            .state = index;
                                      },
                                      onWatchPressed: () {
                                        if (currentEpisodes
                                            .isNotEmpty) {
                                          dynamic playEpisode;

                                          final targetEpisodeNum =
                                              watchInfo.lastWatchedEpisode ??
                                                  watchInfo.nextWatchEpisode;

                                          if (targetEpisodeNum != null) {
                                            playEpisode =
                                                currentEpisodes.firstWhere(
                                              (ep) =>
                                                  int.tryParse(
                                                    ep['episode_num']
                                                            ?.toString() ??
                                                        '0',
                                                  ) ==
                                                  targetEpisodeNum,
                                              orElse: () =>
                                                  currentEpisodes.first,
                                            );
                                          } else {
                                            playEpisode =
                                                currentEpisodes.first;
                                          }

                                          final episodeId =
                                              playEpisode['id']
                                                      ?.toString() ??
                                                  playEpisode[
                                                          'episode_id']
                                                      ?.toString() ??
                                                  '';

                                          final episodeNumStr =
                                              playEpisode['episode_num']
                                                      ?.toString() ??
                                                  '1';

                                          final episodeTitle =
                                              playEpisode['title'] ??
                                                  '$episodeNumStr. Bölüm';

                                          final sNum =
                                              watchInfo.lastWatchedSeason ??
                                                  watchInfo.nextWatchSeason ??
                                                  (selectedSeasonIdx + 1);

                                          final eNum =
                                              int.tryParse(
                                                    episodeNumStr,
                                                  ) ??
                                                  1;

                                          final duration =
                                              playEpisode['info']
                                                      ?['duration'] ??
                                                  playEpisode[
                                                      'duration'] ??
                                                  '';

                                          final quality =
                                              playEpisode['info']
                                                      ?['quality'] ??
                                                  playEpisode[
                                                      'quality'] ??
                                                  '';

                                          ref
                                              .read(
                                                mediaInteractionProvider(
                                                  (
                                                    episodeId,
                                                    MediaType.series,
                                                  ),
                                                ).notifier,
                                              )
                                              .updateBadgeOnly(
                                                parentSeriesId: mediaId,
                                                seasonNumber: sNum,
                                                episodeNumber: eNum,
                                              );

                                          SeriesPlaybackController
                                              .launchPlayer(
                                            context: context,
                                            episodeId: episodeId,
                                            seriesId: mediaId,
                                            seasonNumber: sNum,
                                            episodeNumber: eNum,
                                            title:
                                                '$initialTitle S$sNum B$eNum: $episodeTitle',
                                            streamId: episodeId,
                                            mediaType: MediaType.series,
                                            accentColor:
                                                widget.accentColor,
                                            posterUrl: posterUrl,
                                            duration: duration
                                                    .toString()
                                                    .isNotEmpty
                                                ? duration.toString()
                                                : null,
                                            quality: quality
                                                    .toString()
                                                    .isNotEmpty
                                                ? quality.toString()
                                                : null,
                                          );
                                        } else {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Bu sezonda oynatılacak bölüm bulunamadı.',
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                      onFavoritePressed: () {
                                        ref
                                            .read(
                                              mediaInteractionProvider(
                                                (
                                                  mediaId,
                                                  MediaType.series,
                                                ),
                                              ).notifier,
                                            )
                                            .toggleFavorite();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        EpisodesList(
                          episodes: currentEpisodes,
                          accentColor: widget.accentColor,
                          selectedSeasonIndex: selectedSeasonIdx,
                          focusNodes: _episodeFocusNodes,
                          watchFocusNode: _watchFocusNode,
                          onEnsureVisible: _ensureVisible,
                          onEpisodeTap: (episode) {
                            final episodeId =
                                episode['id']?.toString() ??
                                    episode['episode_id']
                                        ?.toString() ??
                                    '';

                            final episodeNumStr =
                                episode['episode_num']?.toString() ??
                                    '1';

                            final episodeTitle = episode['title'] ??
                                '$episodeNumStr. Bölüm';

                            final sNum = selectedSeasonIdx + 1;
                            final eNum =
                                int.tryParse(episodeNumStr) ?? 1;

                            final coverUrl =
                                episode['cover']?.toString() ??
                                    episode['cover_url']?.toString() ??
                                    episode['info']?['movie_image']
                                        ?.toString() ??
                                    episode['info']?['cover']
                                        ?.toString() ??
                                    posterUrl;

                            final duration =
                                episode['info']?['duration'] ??
                                    episode['duration'] ??
                                    '';

                            final quality =
                                episode['info']?['quality'] ??
                                    episode['quality'] ??
                                    '';

                            final formattedTitle =
                                '$initialTitle S$sNum B$eNum: $episodeTitle';

                            SeriesPlaybackController.launchPlayer(
                              context: context,
                              episodeId: episodeId,
                              seriesId: mediaId,
                              seasonNumber: sNum,
                              episodeNumber: eNum,
                              title: formattedTitle,
                              streamId: episodeId,
                              mediaType: MediaType.series,
                              accentColor: widget.accentColor,
                              posterUrl: coverUrl,
                              duration: duration.toString().isNotEmpty
                                  ? duration.toString()
                                  : null,
                              quality: quality.toString().isNotEmpty
                                  ? quality.toString()
                                  : null,
                            );
                          },
                          onDownloadTap: (episode) {
                            final activeProfile =
                                ref.read(activeProfileStreamProvider).value;

                            if (activeProfile == null ||
                                activeProfile.url.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Aktif profil bulunamadı!',
                                  ),
                                ),
                              );
                              return;
                            }

                            final episodeId =
                                episode['id']?.toString() ??
                                    episode['episode_id']
                                        ?.toString() ??
                                    episode['stream_id']?.toString() ??
                                    '';

                            final episodeNumStr =
                                episode['episode_num']?.toString() ??
                                    '1';

                            final episodeTitle = episode['title'] ??
                                '$episodeNumStr. Bölüm';

                            final sNum = selectedSeasonIdx + 1;
                            final eNum =
                                int.tryParse(episodeNumStr) ?? 1;

                            final coverUrl =
                                episode['cover']?.toString() ??
                                    episode['cover_url']?.toString() ??
                                    episode['info']?['movie_image']
                                        ?.toString() ??
                                    episode['info']?['cover']
                                        ?.toString() ??
                                    posterUrl;

                            final duration =
                                episode['info']?['duration'] ??
                                    episode['duration'] ??
                                    '';

                            final quality =
                                episode['info']?['quality'] ??
                                    episode['quality'] ??
                                    '';

                            final containerExtension =
                                episode['info']
                                        ?['container_extension'] ??
                                    episode['container_extension'] ??
                                    'mp4';

                            ref
                                .read(downloadProvider(episodeId).notifier)
                                .startDownload(
                              mediaId: episodeId,
                              streamId: episodeId,
                              title: episodeTitle,
                              posterUrl: coverUrl,
                              profileId: activeProfile.id.toString(),
                              mediaType: MediaType.series,
                              serverUrl: activeProfile.url,
                              username: activeProfile.username ?? '',
                              password: activeProfile.password ?? '',
                              containerExtension:
                                  containerExtension.toString(),
                              duration: duration.toString().isNotEmpty
                                  ? duration.toString()
                                  : null,
                              quality: quality.toString().isNotEmpty
                                  ? quality.toString()
                                  : null,
                              seasonNumber: sNum,
                              episodeNumber: eNum,
                              episodeTitle: episodeTitle,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isScreenLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.35),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D212C)
                          .withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF2C3141),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(
                        color: widget.accentColor,
                        strokeWidth: 3.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _extractBackdropUrl(Map data, Map info) {
    final possibleKeys = [
      info['backdrop_path'],
      info['backdrop'],
      info['background'],
      info['fanart'],
      data['backdrop_path'],
      data['backdrop'],
    ];

    for (final val in possibleKeys) {
      if (val == null) continue;

      if (val is String && val.trim().isNotEmpty) {
        return val.trim();
      }

      if (val is List && val.isNotEmpty) {
        final firstItem = val.first?.toString();

        if (firstItem != null && firstItem.trim().isNotEmpty) {
          return firstItem.trim();
        }
      }
    }

    return '';
  }

  void _showFullTextModal(
    BuildContext context,
    String title,
    String content,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1D212C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(
            color: Color(0xFF2C3141),
            width: 1,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Text(
              content,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Kapat',
              style: TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
