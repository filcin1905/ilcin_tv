// lib/features/live_tv/presentation/widgets/content/live_content_panel.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilcin_tv/core/player/controls/video_ratio.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/core/player/media3/media3_controller.dart';
import 'package:ilcin_tv/core/player/presentation/custom_video_player.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';
import 'live_epg.dart';

class LiveContentPanel extends StatefulWidget {
  final Widget currentEpgInfoArea;
  final Color accentColor;
  final String selectedChannelName;
  final Map<String, dynamic> currentProgram;
  final List<Map<String, dynamic>> upcomingPrograms;
  final Media3Controller controller;
  final String? playerErrorMessage;
  final String currentStreamUrl;
  final VoidCallback onFullScreenTap;

  const LiveContentPanel({
    super.key,
    required this.currentEpgInfoArea,
    required this.accentColor,
    required this.selectedChannelName,
    required this.currentProgram,
    required this.upcomingPrograms,
    required this.controller,
    this.playerErrorMessage,
    required this.currentStreamUrl,
    required this.onFullScreenTap,
  });

  @override
  State<LiveContentPanel> createState() => _LiveContentPanelState();
}

class _LiveContentPanelState extends State<LiveContentPanel> {
  final ScrollController _descriptionScrollController = ScrollController();
  final ScrollController _epgScrollController = ScrollController();

  @override
  void dispose() {
    _descriptionScrollController.dispose();
    _epgScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredUpcoming = widget.upcomingPrograms.where((prog) {
      if (widget.currentProgram.isEmpty) return true;
      final isSameTitle = prog['title'] == widget.currentProgram['title'];
      final isSameTime = prog['start'] == widget.currentProgram['start'] &&
          prog['end'] == widget.currentProgram['end'];
      return !(isSameTitle && isSameTime);
    }).toList();

    final hasError =
        widget.playerErrorMessage != null && widget.playerErrorMessage!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF131720),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SOL TARAF: Önizleme + Açıklama Kutusu
          Expanded(
            flex: 6,
            child: Column(
              children: [
                // 1. ÖNİZLEME ALANI (AppFocusBorder ile entegre edildi)
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: AppFocusBorder(
                    onTap: hasError ? null : widget.onFullScreenTap,
                    focusedBorderColor: widget.accentColor,
                    borderColor: Colors.white.withValues(alpha: 0.04),
                    borderRadius: 8,
                    enableBackgroundHighlight: !hasError,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: hasError
                          ? Container(
                              color: Colors.black,
                              padding: const EdgeInsets.all(16),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      color: Colors.orangeAccent,
                                      size: 28,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      widget.playerErrorMessage!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12.5,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : CustomVideoPlayer(
                              currentRatio: VideoRatio.fill,
                              controller: widget.controller,
                              accentColor: widget.accentColor,
                              mediaType: MediaType.live,
                              title: widget.selectedChannelName,
                              posterUrl: '',
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // 2. AÇIKLAMA ALANI (Standart yüksekliğini ve genişliğini korur)
                Expanded(
                  child: SizedBox.expand(
                    child: AppFocusBorder(
                      focusedBorderColor: widget.accentColor,
                      borderColor: Colors.white.withValues(alpha: 0.04),
                      borderRadius: 8,
                      enableBackgroundHighlight: false,
                      builder: (context, isFocused) {
                        return Focus(
                          onKeyEvent: (node, event) {
                            if (event is KeyDownEvent && _descriptionScrollController.hasClients) {
                              final maxScroll = _descriptionScrollController.position.maxScrollExtent;
                              final currentScroll = _descriptionScrollController.offset;

                              if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                                if (currentScroll < maxScroll) {
                                  _descriptionScrollController.animateTo(
                                    currentScroll + 40,
                                    duration: const Duration(milliseconds: 100),
                                    curve: Curves.easeOut,
                                  );
                                  return KeyEventResult.handled;
                                }
                              } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                                if (currentScroll > 0) {
                                  _descriptionScrollController.animateTo(
                                    currentScroll - 40,
                                    duration: const Duration(milliseconds: 100),
                                    curve: Curves.easeOut,
                                  );
                                  return KeyEventResult.handled;
                                }
                              }
                            }
                            return KeyEventResult.ignored;
                          },
                          child: SizedBox.expand(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: SingleChildScrollView(
                                controller: _descriptionScrollController,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: widget.currentEpgInfoArea,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 6),

          // SAĞ TARAF: Yayın Akışı Listesi (Genişletildi)
          Expanded(
            flex: 5,
            child: AppFocusBorder(
              focusedBorderColor: widget.accentColor,
              borderColor: Colors.white.withValues(alpha: 0.04),
              borderRadius: 8,
              enableBackgroundHighlight: false,
              builder: (context, isFocused) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.live_tv_rounded,
                              size: 18,
                              color: widget.accentColor,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Yayın Akışı',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                      Expanded(
                        child: (widget.currentProgram.isEmpty && filteredUpcoming.isEmpty)
                            ? const Center(
                                child: Text(
                                  'Yayın akışı bulunamadı',
                                  style: TextStyle(color: Colors.white54, fontSize: 12),
                                ),
                              )
                            : ListView.builder(
                                controller: _epgScrollController,
                                padding: EdgeInsets.zero,
                                itemCount: (widget.currentProgram.isNotEmpty &&
                                            widget.currentProgram['title'] != null
                                        ? 1
                                        : 0) +
                                    filteredUpcoming.length,
                                itemBuilder: (context, index) {
                                  final bool hasCurrent = widget.currentProgram.isNotEmpty &&
                                      widget.currentProgram['title'] != null;

                                  if (hasCurrent && index == 0) {
                                    return LiveEpgTile(
                                      program: widget.currentProgram,
                                      isCurrent: true,
                                      accentColor: widget.accentColor,
                                    );
                                  }

                                  final int upcomingIndex = hasCurrent ? index - 1 : index;
                                  final prog = filteredUpcoming[upcomingIndex];

                                  return LiveEpgTile(
                                    program: prog,
                                    isCurrent: false,
                                    accentColor: widget.accentColor,
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}