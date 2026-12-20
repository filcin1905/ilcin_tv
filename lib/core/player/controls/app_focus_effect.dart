// core/player/presentation/controls/app_focus_effect.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppFocusEffect extends StatefulWidget {
  final Widget child;
  final Color accentColor;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? baseBackgroundColor;
  final double scaleFactor;

  const AppFocusEffect({
    super.key,
    required this.child,
    required this.accentColor,
    this.onTap,
    this.borderRadius,
    this.padding,
    this.baseBackgroundColor,
    this.scaleFactor = 1.03, // Hafif ve zarif bir büyüme oranı
  });

  @override
  State<AppFocusEffect> createState() => _AppFocusEffectState();
}

class _AppFocusEffectState extends State<AppFocusEffect> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (hasFocus) {
        setState(() {
          _hasFocus = hasFocus;
        });
      },
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.select ||
             event.logicalKey == LogicalKeyboardKey.enter ||
             event.logicalKey == LogicalKeyboardKey.space ||
             event.logicalKey == LogicalKeyboardKey.numpadEnter ||
             event.logicalKey == LogicalKeyboardKey.gameButtonA)) {
          if (widget.onTap != null) {
            widget.onTap!();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _hasFocus ? widget.scaleFactor : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: widget.padding ?? EdgeInsets.zero,
            decoration: BoxDecoration(
              // Border KESİNLİKLE YOK! Sadece yumuşak AccentColor tabanlı arka plan ve hafif parlama
              color: _hasFocus 
                  ? widget.accentColor.withValues(alpha: 0.12) // Göz yormayan şeffaf ton (0.3'ten düşürüldü)
                  : (widget.baseBackgroundColor ?? Colors.white.withValues(alpha: 0.05)), // Normal hal
              borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
              boxShadow: _hasFocus
                  ? [
                      BoxShadow(
                        color: widget.accentColor.withValues(alpha: 0.20), // Gölge parlaması yumuşatıldı
                        blurRadius: 8,
                        spreadRadius: 0,
                      )
                    ]
                  : [],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}