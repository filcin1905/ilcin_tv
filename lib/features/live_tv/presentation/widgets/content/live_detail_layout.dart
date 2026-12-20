// lib/features/live_tv/presentation/widgets/live_detail_layout.dart

import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/player/controls/video_ratio.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/core/player/media3/media3_controller.dart';
import 'package:ilcin_tv/core/player/overlay/media_play_screen.dart';
import 'package:ilcin_tv/core/widgets/category/category_sidebar_item_model.dart';
import '../../../data/models/live_channel_sidebar_item_model.dart';
import '../sidebar/live_category_sidebar.dart';
import '../sidebar/live_channel_sidebar.dart';
import 'live_content_panel.dart';
import 'live_header.dart';

class LiveDetailLayout extends StatefulWidget {
  final String title;
  final Color accentColor;
  final String currentStreamUrl;
  final Media3Controller controller;
  final String? playerErrorMessage;

  final String channelId;

  final List<LiveChannelSidebarItemModel> sidebarItems;
  final String selectedSidebarId;
  final ValueChanged<String> onSidebarItemChanged;
  final VoidCallback? onBackPressed;

  final List<CategorySidebarItemModel> categoryItems;
  final String selectedCategoryId;
  final ValueChanged<String> onCategoryChanged;

  final String selectedItemName;

  final Widget currentEpgInfoArea;
  final String selectedChannelName;
  final Map<String, dynamic> currentProgram;
  final List<Map<String, dynamic>> upcomingPrograms;

  final bool isSearching;
  final ValueChanged<bool> onSearchToggled;
  final ValueChanged<String> onSearchQueryChanged;
  final String searchQuery;

  const LiveDetailLayout({
    super.key,
    required this.title,
    required this.accentColor,
    required this.currentStreamUrl,
    required this.controller,
    this.playerErrorMessage,
    required this.channelId,
    required this.sidebarItems,
    required this.selectedSidebarId,
    required this.onSidebarItemChanged,
    required this.categoryItems,
    required this.selectedCategoryId,
    required this.onCategoryChanged,
    required this.selectedItemName,
    required this.currentEpgInfoArea,
    required this.selectedChannelName,
    required this.currentProgram,
    required this.upcomingPrograms,
    required this.isSearching,
    required this.onSearchToggled,
    required this.onSearchQueryChanged,
    required this.searchQuery,
    this.onBackPressed,
  });

  @override
  State<LiveDetailLayout> createState() => _LiveDetailLayoutState();
}

class _LiveDetailLayoutState extends State<LiveDetailLayout> {
  bool _isCategoryPanelOpen = false;
  bool _isFullScreen = false;

  @override
  Widget build(BuildContext context) {
    final selectedCategory = widget.categoryItems.firstWhere(
      (cat) => cat.id == widget.selectedCategoryId,
      orElse: () => widget.categoryItems.isNotEmpty
          ? widget.categoryItems.first
          : const CategorySidebarItemModel(id: '', name: 'Kategori Seç'),
    );

    return PopScope(
      canPop: !_isCategoryPanelOpen && !_isFullScreen,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_isFullScreen) {
          setState(() => _isFullScreen = false);
        } else if (_isCategoryPanelOpen) {
          setState(() => _isCategoryPanelOpen = false);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F1117),
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          left: false,
          right: false,
          child: Stack(
            children: [
              // 1. KATMAN: Normal Görünüm (Sol Menü, Önizleme, EPG)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: FocusScope(
                  canRequestFocus: !_isCategoryPanelOpen && !_isFullScreen,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 255,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF151922),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: LiveChannelSidebar(
                            title: widget.title,
                            accentColor: widget.accentColor,
                            items: widget.sidebarItems,
                            selectedId: widget.selectedSidebarId,
                            onItemSelected: widget.onSidebarItemChanged,
                            onBackPressed: widget.onBackPressed,
                            selectedCategoryName: selectedCategory.name,
                            isCategoryPanelOpen: _isCategoryPanelOpen,
                            onCategoryToggle: () {
                              setState(() {
                                _isCategoryPanelOpen = !_isCategoryPanelOpen;
                              });
                            },
                            isSearching: widget.isSearching,
                            onSearchToggled: widget.onSearchToggled,
                            onSearchQueryChanged: widget.onSearchQueryChanged,
                            searchQuery: widget.searchQuery,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          children: [
                            LiveHeader(
                              channelId: widget.channelId,
                              selectedItemName: widget.selectedItemName,
                              accentColor: widget.accentColor,
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: _isFullScreen
                                  ? const ColoredBox(color: Colors.black)
                                  : LiveContentPanel(
                                      controller: widget.controller,
                                      playerErrorMessage: widget.playerErrorMessage,
                                      currentStreamUrl: widget.currentStreamUrl,
                                      accentColor: widget.accentColor,
                                      selectedChannelName: widget.selectedChannelName,
                                      currentProgram: widget.currentProgram,
                                      upcomingPrograms: widget.upcomingPrograms,
                                      currentEpgInfoArea: widget.currentEpgInfoArea,
                                      onFullScreenTap: () {
                                        if (widget.playerErrorMessage != null) return;
                                        setState(() {
                                          _isFullScreen = true;
                                        });
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. KATMAN: Kategori Paneli
              if (_isCategoryPanelOpen) ...[
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => setState(() => _isCategoryPanelOpen = false),
                    child: Container(color: Colors.black.withValues(alpha: 0.4)),
                  ),
                ),
                Positioned(
                  left: 285,
                  top: 8,
                  bottom: 8,
                  width: 265,
                  child: FocusScope(
                    autofocus: true,
                    child: Material(
                      color: Colors.transparent,
                      child: LiveCategorySidebar(
                        categoryItems: widget.categoryItems,
                        selectedCategoryId: widget.selectedCategoryId,
                        accentColor: widget.accentColor,
                        onCategoryChanged: (catId) {
                          widget.onCategoryChanged(catId);
                          setState(() => _isCategoryPanelOpen = false);
                        },
                        onClose: () => setState(() => _isCategoryPanelOpen = false),
                      ),
                    ),
                  ),
                ),
              ],

              // 3. KATMAN: Tam Ekran Modu
              if (_isFullScreen)
                Positioned.fill(
                  child: MediaPlayScreen(
                    controller: widget.controller,
                    videoUrl: widget.currentStreamUrl,
                    title: widget.selectedChannelName,
                    posterUrl: '',
                    mediaType: MediaType.live,
                    accentColor: widget.accentColor,
                    initialRatio: VideoRatio.fill,
                    onClose: () {
                      setState(() {
                        _isFullScreen = false;
                      });
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}