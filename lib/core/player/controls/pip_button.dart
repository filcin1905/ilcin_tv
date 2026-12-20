// core/player/presentation/controls/pip_button.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:floating/floating.dart';
import 'package:window_manager/window_manager.dart';
import 'app_focus_effect.dart';

class PipButton extends StatefulWidget {
  final VoidCallback? onInteraction;
  final Color accentColor;

  const PipButton({
    super.key,
    this.onInteraction,
    required this.accentColor,
  });

  @override
  State<PipButton> createState() => _PipButtonState();
}

class _PipButtonState extends State<PipButton> {
  Floating? _floating;
  bool _isPipAvailable = false;

  @override
  void initState() {
    super.initState();
    _initPip();
  }

  Future<void> _initPip() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        _floating = Floating();
        bool isAvailable = await _floating!.isPipAvailable;
        if (mounted) {
          setState(() {
            _isPipAvailable = isAvailable;
          });
        }
      } catch (_) {}
    }
  }

  Future<void> _onPipPressed() async {
    widget.onInteraction?.call();

    if (kIsWeb) return;

    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.windows:
        case TargetPlatform.macOS:
        case TargetPlatform.linux:
          await windowManager.setAlwaysOnTop(true);
          await windowManager.setSize(const Size(480, 270));
          break;

        case TargetPlatform.android:
        case TargetPlatform.iOS:
          if (_isPipAvailable && _floating != null) {
            await _floating!.enable(
              ImmediatePiP(
                aspectRatio: Rational(16, 9),
              ),
            );
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Bu cihaz PiP modunu desteklemiyor.")),
              );
            }
          }
          break;
        default:
          break;
      }
    } catch (_) {
      // Platform desteklemediği durumlarda uygulamanın çökmesi engellenir
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppFocusEffect(
      accentColor: widget.accentColor,
      onTap: _onPipPressed,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(8.0),
      child: const Tooltip(
        message: "Küçük Ekran (PiP)",
        child: Icon(
          Icons.picture_in_picture_alt,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}