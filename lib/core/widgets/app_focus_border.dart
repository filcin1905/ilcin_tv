// lib/core/widgets/app_focus_border.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppFocusBorder extends StatefulWidget {
  final Widget? child;
  final Widget Function(BuildContext context, bool isFocused)? builder;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final Color? borderColor; 
  final Color? activeColor; 
  final Color? focusedBorderColor; 
  final Color? backgroundColor; 
  final Color? focusedBackgroundColor; 
  final dynamic borderRadius; 
  final EdgeInsetsGeometry? padding;
  final bool isSelected;
  final bool autofocus;
  final bool enableScale; 
  final double? borderWidth; 
  final double? focusedBorderWidth; 
  final bool enableBackgroundHighlight; // Arka plan vurgusunu tamamen açıp kapatır

  const AppFocusBorder({
    super.key,
    this.child,
    this.builder,
    this.onTap,
    this.focusNode,
    this.borderColor,
    this.activeColor,
    this.focusedBorderColor,
    this.backgroundColor,
    this.focusedBackgroundColor,
    this.borderRadius,
    this.padding,
    this.isSelected = false,
    this.autofocus = false,
    this.enableScale = false,
    this.borderWidth,
    this.focusedBorderWidth,
    this.enableBackgroundHighlight = true,
  }) : assert(child != null || builder != null,
            'child veya builder parametrelerinden biri zorunludur.');

  @override
  State<AppFocusBorder> createState() => _AppFocusBorderState();
}

class _AppFocusBorderState extends State<AppFocusBorder> {
  bool _isHoveredOrFocused = false;

  BorderRadius _resolveBorderRadius() {
    if (widget.borderRadius is BorderRadius) {
      return widget.borderRadius as BorderRadius;
    } else if (widget.borderRadius is double) {
      return BorderRadius.circular(widget.borderRadius as double);
    } else if (widget.borderRadius is int) {
      return BorderRadius.circular((widget.borderRadius as int).toDouble());
    }
    return BorderRadius.circular(12.0);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = _resolveBorderRadius();

    final activeHighlight = widget.focusedBorderColor ??
        widget.activeColor ??
        const Color.fromRGBO(224, 230, 237, 1);

    final isHighlighted = _isHoveredOrFocused || widget.isSelected;

    final baseBgColor = widget.backgroundColor ?? Colors.transparent;
    
    // Kesin Çözüm: enableBackgroundHighlight false ise arka planı ASLA değiştirme, baseBgColor neyse o kalsın.
    final effectiveBackgroundColor = isHighlighted
        ? (widget.enableBackgroundHighlight
            ? (widget.focusedBackgroundColor ??
                (widget.backgroundColor != null
                    ? Color.alphaBlend(activeHighlight.withValues(alpha: 0.22), baseBgColor)
                    : activeHighlight.withValues(alpha: 0.15)))
            : baseBgColor)
        : baseBgColor;

    final effectiveBorderColor = isHighlighted
        ? activeHighlight
        : (widget.borderColor ?? Colors.transparent);

    final double fixedWidth = widget.focusedBorderWidth ?? widget.borderWidth ?? 2.0;

    Widget containerWidget = AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      curve: Curves.fastOutSlowIn,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: effectiveBackgroundColor,
        borderRadius: effectiveRadius,
        border: Border.all(
          color: effectiveBorderColor,
          width: fixedWidth,
        ),
        boxShadow: isHighlighted ? [
          BoxShadow(
            color: activeHighlight.withValues(alpha: 0.25),
            blurRadius: 8,
            spreadRadius: 0,
          )
        ] : [],
      ),
      child: widget.builder != null
          ? widget.builder!(context, isHighlighted)
          : widget.child,
    );

    if (widget.enableScale) {
      containerWidget = TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 1.0, end: isHighlighted ? 1.04 : 1.0),
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
        child: containerWidget,
      );
    }

    return Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onFocusChange: (focused) => setState(() => _isHoveredOrFocused = focused),
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && widget.onTap != null) {
          const selectKeys = [
            LogicalKeyboardKey.select,
            LogicalKeyboardKey.enter,
            LogicalKeyboardKey.numpadEnter,
            LogicalKeyboardKey.space,
            LogicalKeyboardKey.gameButtonA,
          ];
          if (selectKeys.contains(event.logicalKey)) {
            widget.onTap!();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHoveredOrFocused = true),
        onExit: (_) => setState(() => _isHoveredOrFocused = false),
        cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          onTap: widget.onTap,
          child: containerWidget,
        ),
      ),
    );
  }
}