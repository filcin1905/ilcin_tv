// core/player/presentation/controls/player_settings_dialog.dart

import 'package:flutter/material.dart';
import '../media3/media3_controller.dart';
import '../../widgets/app_focus_border.dart';

class PlayerSettingsDialog extends StatefulWidget {
  final Media3Controller controller;
  final Color accentColor;
  final VoidCallback? onInteraction;

  const PlayerSettingsDialog({
    super.key,
    required this.controller,
    required this.accentColor,
    this.onInteraction,
  });

  @override
  State<PlayerSettingsDialog> createState() => _PlayerSettingsDialogState();
}

class _PlayerSettingsDialogState extends State<PlayerSettingsDialog> {
  bool _loadingTracks = false;

  @override
  void initState() {
    super.initState();
    _loadTracks();
  }

  Future<void> _loadTracks() async {
    setState(() => _loadingTracks = true);
    try {
      await widget.controller.refreshTracks();
    } finally {
      if (mounted) {
        setState(() => _loadingTracks = false);
      }
    }
  }

  String _formatTrackTitle(Media3TrackOption track) {
    final cleanLabel = track.label.trim();
    final lang = track.language.trim().toUpperCase();
    if (lang.isEmpty || cleanLabel.toUpperCase() == lang) {
      return cleanLabel.isEmpty ? 'Kanal ${track.trackIndex + 1}' : cleanLabel;
    }
    return '$cleanLabel ($lang)';
  }

  Future<void> _handleSelectAudio(Media3TrackOption track) async {
    widget.onInteraction?.call();
    setState(() => _loadingTracks = true);
    try {
      await widget.controller.selectAudioTrack(track);
    } finally {
      if (mounted) {
        setState(() => _loadingTracks = false);
      }
    }
  }

  Future<void> _handleSelectSubtitle(Media3TrackOption? track) async {
    widget.onInteraction?.call();
    setState(() => _loadingTracks = true);
    try {
      await widget.controller.selectSubtitleTrack(track);
    } finally {
      if (mounted) {
        setState(() => _loadingTracks = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final width = widget.controller.videoWidth;
        final height = widget.controller.videoHeight;
        final resolutionText = (width > 0 && height > 0) ? '${height}p' : 'Bilinmiyor';

        final audioTracks = widget.controller.audioTracks;
        final subtitleTracks = widget.controller.subtitleTracks;
        final anySubtitleSelected = subtitleTracks.any((t) => t.isSelected);

        return Container(
          width: 380,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF151922),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.tune_rounded, color: widget.accentColor, size: 22),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Oynatıcı Ayarları',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (_loadingTracks)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: widget.accentColor,
                          ),
                        ),
                      ),
                    AppFocusBorder(
                      onTap: () => Navigator.of(context).pop(),
                      activeColor: widget.accentColor,
                      borderRadius: 20,
                      padding: const EdgeInsets.all(4),
                      enableScale: false,
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white54,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white10, height: 1),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Görüntü Kalitesi',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F1117),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.high_quality, color: Colors.white54, size: 18),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Mevcut Çözünürlük',
                                style: TextStyle(color: Colors.white, fontSize: 12.5),
                              ),
                            ),
                            Text(
                              resolutionText,
                              style: TextStyle(
                                color: widget.accentColor,
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Ses / Dublaj',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (audioTracks.isEmpty)
                        _EmptyTrackInfo(
                          icon: Icons.audiotrack_rounded,
                          text: 'Ek ses/dublaj kanalı bulunamadı.',
                        )
                      else
                        ...audioTracks.map(
                          (track) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: _TrackOptionTile(
                              title: _formatTrackTitle(track),
                              selected: track.isSelected,
                              accentColor: widget.accentColor,
                              leadingIcon: Icons.audiotrack_rounded,
                              onTap: () => _handleSelectAudio(track),
                            ),
                          ),
                        ),
                      const SizedBox(height: 14),
                      const Text(
                        'Altyazı',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: _TrackOptionTile(
                          title: 'Kapalı',
                          selected: !anySubtitleSelected,
                          accentColor: widget.accentColor,
                          leadingIcon: Icons.subtitles_off_rounded,
                          onTap: () => _handleSelectSubtitle(null),
                        ),
                      ),
                      if (subtitleTracks.isEmpty)
                        _EmptyTrackInfo(
                          icon: Icons.closed_caption_disabled_rounded,
                          text: 'Gömülü altyazı kanalı bulunamadı.',
                        )
                      else
                        ...subtitleTracks.map(
                          (track) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: _TrackOptionTile(
                              title: _formatTrackTitle(track),
                              selected: track.isSelected,
                              accentColor: widget.accentColor,
                              leadingIcon: Icons.subtitles_rounded,
                              onTap: () => _handleSelectSubtitle(track),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TrackOptionTile extends StatelessWidget {
  const _TrackOptionTile({
    required this.title,
    required this.selected,
    required this.accentColor,
    required this.leadingIcon,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final Color accentColor;
  final IconData leadingIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppFocusBorder(
      onTap: onTap,
      activeColor: accentColor,
      borderRadius: 8,
      enableScale: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? accentColor.withValues(alpha: 0.16) : const Color(0xFF0F1117),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? accentColor : Colors.white12,
          ),
        ),
        child: Row(
          children: [
            Icon(
              leadingIcon,
              color: selected ? accentColor : Colors.white54,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.white70,
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              Icon(
                Icons.check_rounded,
                color: accentColor,
                size: 18,
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTrackInfo extends StatelessWidget {
  const _EmptyTrackInfo({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1117),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white38, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}