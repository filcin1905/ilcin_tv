// lib/features/live_tv/presentation/live_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/widgets/category/category_sidebar_item_model.dart';
import '../../data/models/live_channel_sidebar_item_model.dart';
import '../widgets/content/live_detail_layout.dart';
import '../controller/live_detail_controller.dart';
import '../../data/models/epg_model.dart';
import '../../data/models/channel_model.dart';

class LiveDetailScreen extends StatefulWidget {
  final Map<String, dynamic> initialChannel;
  final Color accentColor;

  const LiveDetailScreen({
    super.key,
    required this.initialChannel,
    required this.accentColor,
  });

  @override
  State<LiveDetailScreen> createState() => _LiveDetailScreenState();
}

class _LiveDetailScreenState extends State<LiveDetailScreen> {
  late final LiveDetailController _controller;

  @override
  void initState() {
    super.initState();

    _controller = LiveDetailController(
      initialChannel: widget.initialChannel,
      onStateChanged: () {
        if (mounted) setState(() {});
      },
      onStreamChanged: (url) {},
    );
    _controller.init(setState);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fallbackChannelId = widget.initialChannel['stream_id']?.toString() ?? '';
    final fallbackChannelName = widget.initialChannel['name']?.toString() ?? 'Canlı Yayın';
    final fallbackCategoryId = widget.initialChannel['category_id']?.toString() ?? '';

    final selectedChannelObj = _controller.filteredChannels.firstWhere(
      (ch) => ch.streamId == _controller.selectedChannelId,
      orElse: () => _controller.filteredChannels.isNotEmpty
          ? _controller.filteredChannels.first
          : ChannelModel(
              streamId: fallbackChannelId,
              name: fallbackChannelName,
              categoryId: fallbackCategoryId,
            ),
    );

    final List<LiveChannelSidebarItemModel> sidebarItems = _controller.filteredChannels
        .map<LiveChannelSidebarItemModel>(
          (ch) => LiveChannelSidebarItemModel(
            id: ch.streamId,
            name: ch.name,
          ),
        )
        .toList();

    final List<CategorySidebarItemModel> categoryItems = _controller.categories
        .map<CategorySidebarItemModel>(
          (cat) => CategorySidebarItemModel(
            id: cat.categoryId,
            name: cat.categoryName,
          ),
        )
        .toList();

    final List<EpgProgramModel> programs = _controller.currentChannelPrograms;

    final EpgProgramModel currentProgramModel = programs.firstWhere(
      (p) => p.isCurrent,
      orElse: () => programs.isNotEmpty
          ? programs.first
          : EpgProgramModel(
              title: _controller.isLoading
                  ? 'Yayın akışı yükleniyor...'
                  : 'Yayın Akışı Bulunamadı',
              start: '',
              end: '',
              description: _controller.isLoading
                  ? 'EPG bilgileri getiriliyor, lütfen bekleyin.'
                  : '',
              isCurrent: false,
            ),
    );

    final Map<String, dynamic> currentProgramMap = <String, dynamic>{
      'title': currentProgramModel.title,
      'start': currentProgramModel.start,
      'end': currentProgramModel.end,
      'description': currentProgramModel.description,
    };

    final List<Map<String, dynamic>> upcomingProgramsList = programs
        .where((p) => p != currentProgramModel)
        .map(
          (p) => <String, dynamic>{
            'title': p.title,
            'start': p.start,
            'end': p.end,
          },
        )
        .toList();

    final String descriptionText = currentProgramModel.description.isNotEmpty
        ? currentProgramModel.description
        : (_controller.isLoading
            ? 'EPG bilgileri getiriliyor, lütfen bekleyin.'
            : 'Bu program için açıklama bulunmuyor.');

    final Widget epgInfoArea = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          currentProgramMap['title']?.toString() ?? '',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        if ((currentProgramMap['start']?.toString() ?? '').isNotEmpty)
          Text(
            "${currentProgramMap['start']} - ${currentProgramMap['end']}",
            style: TextStyle(
              color: widget.accentColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        const SizedBox(height: 8),
        Text(
          descriptionText,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    );

    return LiveDetailLayout(
      controller: _controller.mediaController,
      currentStreamUrl: _controller.currentStreamUrl,
      playerErrorMessage: _controller.playerErrorMessage,
      title: 'Canlı Yayınlar',
      accentColor: widget.accentColor,
      channelId: selectedChannelObj.streamId,
      sidebarItems: sidebarItems,
      selectedSidebarId: _controller.selectedChannelId,
      onSidebarItemChanged: (newStreamId) {
        _controller.changeChannel(newStreamId, setState);
      },
      onBackPressed: () => Navigator.pop(context),
      categoryItems: categoryItems,
      selectedCategoryId: _controller.selectedCategoryId,
      onCategoryChanged: (catId) {
        setState(() {
          _controller.selectedCategoryId = catId;
          final filtered = _controller.filteredChannels;
          if (filtered.isNotEmpty) {
            _controller.changeChannel(filtered.first.streamId, setState);
          }
        });
      },
      selectedItemName: selectedChannelObj.name,
      currentEpgInfoArea: epgInfoArea,
      selectedChannelName: selectedChannelObj.name,
      currentProgram: currentProgramMap,
      upcomingPrograms: upcomingProgramsList,
      isSearching: _controller.isSearching,
      onSearchToggled: (isSearching) {
        setState(() {
          _controller.isSearching = isSearching;
          if (!isSearching) {
            _controller.searchQuery = '';
          }
        });
      },
      onSearchQueryChanged: (query) {
        setState(() {
          _controller.searchQuery = query;
        });
      },
      searchQuery: _controller.searchQuery,
    );
  }
}