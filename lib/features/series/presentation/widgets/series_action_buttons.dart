
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';
import 'package:ilcin_tv/core/utils/device_service.dart';

import '../providers/series_detail_provider.dart';
import 'series_season_dialog.dart';

class SeriesActionButtons extends StatelessWidget {
  final Color accentColor;
  final bool isFavorite;
  final double watchProgress;

  final int? lastWatchedSeason;
  final int? lastWatchedEpisode;
  final int? nextWatchSeason;
  final int? nextWatchEpisode;

  final List seasons;
  final int selectedSeasonIndex;
  final ValueChanged<int> onSeasonSelected;
  final VoidCallback onWatchPressed;
  final VoidCallback onFavoritePressed;
  final ValueChanged<bool>? onFocusChanged;

  final FocusNode watchFocusNode;
  final FocusNode? seasonFocusNode;
  final FocusNode? firstEpisodeFocusNode;
  final FocusNode? topBarFocusNode;

  const SeriesActionButtons({
    super.key,
    required this.accentColor,
    required this.isFavorite,
    this.watchProgress = 0.0,
    this.lastWatchedSeason,
    this.lastWatchedEpisode,
    this.nextWatchSeason,
    this.nextWatchEpisode,
    required this.seasons,
    required this.selectedSeasonIndex,
    required this.onSeasonSelected,
    required this.onWatchPressed,
    required this.onFavoritePressed,
    required this.watchFocusNode,
    this.seasonFocusNode,
    this.firstEpisodeFocusNode,
    this.topBarFocusNode,
    this.onFocusChanged,
  });

  void _showSeasonDialog(BuildContext context) {
    SeriesSeasonDialog.show(
      context: context,
      seasons: seasons,
      selectedSeasonIndex: selectedSeasonIndex,
      onSeasonSelected: onSeasonSelected,
      accentColor: accentColor,
    );
  }

  void _focusFirstEpisode() {
    final node = firstEpisodeFocusNode;
    if (node == null) return;

    node.requestFocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!node.hasFocus) return;

      final itemContext = node.context;
      if (itemContext == null || !itemContext.mounted) return;

      Scrollable.ensureVisible(
        itemContext,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        alignment: 0.5,
      );
    });
  }

  KeyEventResult _handleWatchKey(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
        if (seasonFocusNode != null) {
          seasonFocusNode!.requestFocus();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;

      case LogicalKeyboardKey.arrowDown:
        if (firstEpisodeFocusNode != null) {
          _focusFirstEpisode();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;

      case LogicalKeyboardKey.arrowUp:
        if (topBarFocusNode != null) {
          topBarFocusNode!.requestFocus();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;

      case LogicalKeyboardKey.arrowLeft:
        return KeyEventResult.handled;

      default:
        return KeyEventResult.ignored;
    }
  }

  KeyEventResult _handleSeasonKey(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        watchFocusNode.requestFocus();
        return KeyEventResult.handled;

      case LogicalKeyboardKey.arrowDown:
        if (firstEpisodeFocusNode != null) {
          _focusFirstEpisode();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;

      case LogicalKeyboardKey.arrowUp:
        watchFocusNode.requestFocus();
        return KeyEventResult.handled;

      case LogicalKeyboardKey.arrowRight:
        return KeyEventResult.handled;

      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = watchProgress >= 0.95;

    final displaySeason =
        lastWatchedSeason ?? nextWatchSeason ?? 1;
    final displayEpisode =
        lastWatchedEpisode ?? nextWatchEpisode ?? 1;

    String watchButtonText;
    if (isCompleted && nextWatchSeason == null) {
      watchButtonText = 'Tekrar İzle';
    } else if (watchProgress > 0.0 ||
        (lastWatchedSeason != null && lastWatchedEpisode != null) ||
        (nextWatchSeason != null && nextWatchEpisode != null)) {
      watchButtonText =
          'Devam Et - S$displaySeason B$displayEpisode';
    } else {
      watchButtonText = 'İzle - S$displaySeason B$displayEpisode';
    }

    final watchButtonIcon = isCompleted && nextWatchSeason == null
        ? Icons.replay_rounded
        : Icons.play_arrow_rounded;

    final fillFactor =
        watchProgress > 0.0 ? watchProgress.clamp(0.0, 1.0) : 0.0;
    final showFill = fillFactor > 0.0 && !isCompleted;

    final currentSeason = seasons.isNotEmpty &&
            selectedSeasonIndex >= 0 &&
            selectedSeasonIndex < seasons.length &&
            seasons[selectedSeasonIndex] is Map
        ? seasons[selectedSeasonIndex] as Map<String, dynamic>
        : null;

    final seasonDisplayText =
        formatSeasonTitle(currentSeason, selectedSeasonIndex);

    return Row(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 160,
            maxWidth: 200,
          ),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) => _handleWatchKey(event),
            onFocusChange: onFocusChanged,
            child: AppFocusBorder(
              focusNode: watchFocusNode,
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
                              color: accentColor.withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                watchButtonIcon,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  watchButtonText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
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
        ),
        if (seasons.isNotEmpty) ...[
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: 130,
              maxWidth: 160,
            ),
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: (_, event) => _handleSeasonKey(event),
              onFocusChange: onFocusChanged,
              child: AppFocusBorder(
                focusNode: seasonFocusNode,
                borderRadius: BorderRadius.circular(8),
                backgroundColor: const Color(0xFF1D212C),
                focusedBackgroundColor: const Color(0xFF2C3141),
                borderColor: const Color(0xFF2C3141),
                focusedBorderColor: accentColor,
                focusedBorderWidth: 2.5,
                onTap: () => _showSeasonDialog(context),
                child: SizedBox(
                  height: 42,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            seasonDisplayText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.white70,
                          size: 18,
                        ),
                      ],
                    ),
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
