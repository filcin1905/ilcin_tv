// profile_header.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:ilcin_tv/core/utils/device_service.dart';

class ProfileHeader extends StatelessWidget {
  final bool isEditMode;
  final VoidCallback onToggleEditMode;

  const ProfileHeader({
    super.key,
    required this.isEditMode,
    required this.onToggleEditMode,
  });

  bool _isSelectKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final key = event.logicalKey;
    return key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.gameButtonSelect ||
        key == LogicalKeyboardKey.space;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      left: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20.0),
        child: Row(
          children: [
            // Geri Butonu
            Focus(
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                    return KeyEventResult.handled;
                  }
                  if (_isSelectKey(event)) {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: Builder(builder: (context) {
                final hasFocus = Focus.of(context).hasFocus;
                return InkWell(
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                  },
                  borderRadius: BorderRadius.circular(8),
                  splashColor: DeviceService.isTV ? Colors.transparent : null,
                  highlightColor: DeviceService.isTV ? Colors.transparent : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: hasFocus ? const Color(0xFF1D212C) : Colors.transparent,
                      border: Border.all(
                        color: hasFocus ? Colors.white : Colors.transparent,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                );
              }),
            ),

            const Spacer(),

            // İşlemler / Bitti Butonu
            Focus(
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                    return KeyEventResult.handled;
                  }
                  if (_isSelectKey(event)) {
                    onToggleEditMode();
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: Builder(builder: (context) {
                final hasFocus = Focus.of(context).hasFocus;
                return InkWell(
                  onTap: onToggleEditMode,
                  borderRadius: BorderRadius.circular(8),
                  splashColor: DeviceService.isTV ? Colors.transparent : null,
                  highlightColor: DeviceService.isTV ? Colors.transparent : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: hasFocus ? const Color(0xFF1D212C) : Colors.transparent,
                      border: Border.all(
                        color: hasFocus ? Colors.white : Colors.transparent,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isEditMode ? Icons.check_rounded : Icons.settings_rounded,
                          color: isEditMode ? Colors.greenAccent : Colors.white70,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isEditMode ? "BİTTİ" : "İŞLEMLER",
                          style: TextStyle(
                            color: isEditMode ? Colors.greenAccent : Colors.white70,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}