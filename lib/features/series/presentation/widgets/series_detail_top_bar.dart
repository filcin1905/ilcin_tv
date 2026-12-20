
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class SeriesDetailTopBar extends StatelessWidget {
  final String title;
  final Color accentColor;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;

  final FocusNode backFocusNode;
  final FocusNode favoriteFocusNode;
  final FocusNode? watchFocusNode;

  const SeriesDetailTopBar({
    super.key,
    required this.title,
    required this.accentColor,
    required this.isFavorite,
    required this.onFavoritePressed,
    required this.backFocusNode,
    required this.favoriteFocusNode,
    this.watchFocusNode,
  });

  KeyEventResult _handleBackKey(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
        favoriteFocusNode.requestFocus();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowDown:
        watchFocusNode?.requestFocus();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.arrowUp:
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  KeyEventResult _handleFavoriteKey(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        backFocusNode.requestFocus();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowDown:
        watchFocusNode?.requestFocus();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.arrowUp:
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 28, 8),
      child: Row(
        children: [
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) => _handleBackKey(event),
            child: AppFocusBorder(
              focusNode: backFocusNode,
              borderRadius: BorderRadius.circular(8),
              padding: const EdgeInsets.all(6),
              activeColor: accentColor,
              onTap: () => context.pop(),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) => _handleFavoriteKey(event),
            child: AppFocusBorder(
              focusNode: favoriteFocusNode,
              borderRadius: BorderRadius.circular(8),
              padding: const EdgeInsets.all(8),
              activeColor: accentColor,
              onTap: onFavoritePressed,
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_outline_rounded,
                color: isFavorite ? Colors.redAccent : Colors.white70,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
