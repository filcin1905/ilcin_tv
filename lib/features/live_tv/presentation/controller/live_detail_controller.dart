// lib/features/live_tv/presentation/controller/live_detail_controller.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/player/media3/media3_controller.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import '../../data/repositories/live_repository.dart';
import '../../data/models/channel_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/epg_model.dart';

class LiveDetailController {
  final Map<String, dynamic>? initialChannel;
  final VoidCallback onStateChanged;
  final ValueChanged<String>? onStreamChanged;

  LiveDetailController({
    required this.initialChannel,
    required this.onStateChanged,
    this.onStreamChanged,
  });

  final LiveRepository _repository = LiveRepository();

  final Media3Controller mediaController = Media3Controller();
  bool isVideoInitialized = false;

  bool isLoading = true;
  String? playerErrorMessage;

  List<ChannelModel> channels = [];
  List<CategoryModel> categories = [];
  dynamic epgData;

  Map<String, List<ChannelModel>> _channelsByCategoryMap = {};

  String _cachedEpgChannelId = '';
  List<EpgProgramModel> _cachedEpgPrograms = [];

  String selectedChannelId = '';
  String selectedCategoryId = '';

  bool isSearching = false;
  String searchQuery = '';

  Timer? timer;

  String serverUrl = '';
  String username = '';
  String password = '';

  bool _isChangingChannel = false;
  bool _isDisposed = false;
  int _sessionGeneration = 0;

  void init(void Function(VoidCallback) setStateCallback) {
    _isDisposed = false;
    loadDataFromDisk(setStateCallback);
    timer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (_isDisposed) return;
      _cachedEpgChannelId = '';
      setStateCallback(() {});
    });
  }

  void dispose() {
    _isDisposed = true;
    _sessionGeneration++;
    timer?.cancel();
    isVideoInitialized = false;
    try {
      mediaController.dispose();
    } catch (_) {}
  }

  String _buildStreamUrl(String channelId) {
    if (serverUrl.isEmpty || channelId.isEmpty) return '';
    return '$serverUrl/live/$username/$password/$channelId.m3u8';
  }

  String _mapPlaybackError(Object error) {
    final msg = error.toString();
    if (msg.contains('NO_EXCEEDS_CAPABILITIES') || msg.contains('video/hevc')) {
      return 'Bu yayının görüntü profili (ör. 4K / 10-bit HEVC) bu cihaz tarafından desteklenmiyor.';
    }
    if (msg.contains('ExoPlaybackException') || msg.contains('VideoError')) {
      return 'Yayın oynatılırken bir oynatıcı hatası oluştu.';
    }
    return 'Yayın başlatılamadı. Lütfen başka bir kanal deneyin.';
  }

  Future<void> _initializeStreamAsync({
    required String streamUrl,
    required int generation,
    required void Function(VoidCallback) setStateCallback,
  }) async {
    if (streamUrl.isEmpty) {
      playerErrorMessage = 'Geçerli yayın bağlantısı bulunamadı.';
      isVideoInitialized = false;
      if (!_isDisposed && generation == _sessionGeneration) {
        setStateCallback(() {});
      }
      return;
    }

    try {
      await mediaController.open(streamUrl);
      await mediaController.play();

      if (_isDisposed || generation != _sessionGeneration) {
        return;
      }

      isVideoInitialized = true;
      playerErrorMessage = null;

      if (!_isDisposed && generation == _sessionGeneration) {
        setStateCallback(() {});
      }
    } catch (playerErr) {
      debugPrint('Oynatıcı başlatma hatası: $playerErr');

      if (!_isDisposed && generation == _sessionGeneration) {
        isVideoInitialized = false;
        playerErrorMessage = _mapPlaybackError(playerErr);
        setStateCallback(() {});
      }
    }
  }

  Future<void> loadDataFromDisk(void Function(VoidCallback) setStateCallback) async {
    playerErrorMessage = null;
    final int currentGen = ++_sessionGeneration;

    try {
      final ProfileModel? activeProfile = await _repository.fetchActiveProfile();

      if (_isDisposed || currentGen != _sessionGeneration) return;

      if (activeProfile != null) {
        serverUrl = activeProfile.url;
        username = activeProfile.username ?? '';
        password = activeProfile.password ?? '';

        final profileIdStr = activeProfile.id.toString();

        List<ChannelModel> loadedChannels = [];
        if (initialChannel != null && initialChannel!['channels'] != null) {
          final rawList = initialChannel!['channels'];
          if (rawList is List) {
            loadedChannels = rawList.map((ch) {
              final map = ch is Map<String, dynamic> ? ch : Map<String, dynamic>.from(ch as Map);
              return ChannelModel.fromJson(map);
            }).toList();
          }
        }

        if (loadedChannels.isEmpty) {
          loadedChannels = await _repository.fetchChannels(profileIdStr);
        }

        final loadedCategories = await _repository.fetchCategories(profileIdStr);
        final epgsData = await _repository.fetchEpgData(profileIdStr);

        if (_isDisposed || currentGen != _sessionGeneration) return;

        _buildChannelCategoryMap(loadedChannels);

        String targetCategoryId = '';
        String targetChannelId = '';

        if (initialChannel != null) {
          final rawChannel = initialChannel!['channel'] ?? initialChannel;
          if (rawChannel is Map) {
            targetChannelId = rawChannel['stream_id']?.toString() ?? rawChannel['id']?.toString() ?? '';
            targetCategoryId = rawChannel['category_id']?.toString() ?? rawChannel['category_ids']?.toString() ?? '';
          }
          if (targetCategoryId.isEmpty) {
            targetCategoryId = initialChannel!['selectedCategoryId']?.toString() ?? '';
          }
        }

        if (targetCategoryId.isEmpty || targetCategoryId == 'ALL') {
          if (loadedCategories.isNotEmpty) {
            targetCategoryId = loadedCategories.first.categoryId;
          }
        }

        List<ChannelModel> filtered = _channelsByCategoryMap[targetCategoryId] ?? [];

        if (filtered.isEmpty && loadedChannels.isNotEmpty && loadedCategories.isNotEmpty) {
          targetCategoryId = loadedCategories.first.categoryId;
          filtered = _channelsByCategoryMap[targetCategoryId] ?? [];
        }

        if (targetChannelId.isEmpty) {
          if (filtered.isNotEmpty) {
            targetChannelId = filtered.first.streamId;
          } else if (loadedChannels.isNotEmpty) {
            targetChannelId = loadedChannels.first.streamId;
          }
        }

        channels = loadedChannels;
        categories = loadedCategories;
        epgData = epgsData;
        selectedCategoryId = targetCategoryId;
        selectedChannelId = targetChannelId;

        final initialStreamUrl = _buildStreamUrl(targetChannelId);
        onStreamChanged?.call(initialStreamUrl);

        setStateCallback(() {
          isLoading = false;
        });

        unawaited(
          _initializeStreamAsync(
            streamUrl: initialStreamUrl,
            generation: currentGen,
            setStateCallback: setStateCallback,
          ),
        );

        if (targetChannelId.isNotEmpty) {
          unawaited(fetchEpgForCurrentChannel(targetChannelId, setStateCallback));
        }
        return;
      }
    } catch (e) {
      debugPrint('Veri yükleme hatası: $e');
      playerErrorMessage = _mapPlaybackError(e);
    }

    if (!_isDisposed && currentGen == _sessionGeneration) {
      setStateCallback(() => isLoading = false);
    }
  }

  void _buildChannelCategoryMap(List<ChannelModel> channelList) {
    final Map<String, List<ChannelModel>> map = {};
    for (final channel in channelList) {
      final catId = channel.categoryId ?? '';
      map.putIfAbsent(catId, () => []).add(channel);
    }
    _channelsByCategoryMap = map;
  }

  Future<void> changeChannel(String newStreamId, void Function(VoidCallback) setStateCallback) async {
    if (newStreamId.isEmpty || newStreamId == selectedChannelId || _isChangingChannel || _isDisposed) {
      return;
    }

    _isChangingChannel = true;
    _cachedEpgChannelId = '';
    final int currentGen = ++_sessionGeneration;

    setStateCallback(() {
      selectedChannelId = newStreamId;
      playerErrorMessage = null;
    });

    final targetUrl = _buildStreamUrl(newStreamId);
    onStreamChanged?.call(targetUrl);

    try {
      if (_isDisposed || currentGen != _sessionGeneration) return;

      await _initializeStreamAsync(
        streamUrl: targetUrl,
        generation: currentGen,
        setStateCallback: setStateCallback,
      );
    } finally {
      _isChangingChannel = false;
    }

    if (!_isDisposed && currentGen == _sessionGeneration) {
      unawaited(fetchEpgForCurrentChannel(newStreamId, setStateCallback));
    }
  }

  Future<void> fetchEpgForCurrentChannel(String streamId, void Function(VoidCallback) setStateCallback) async {
    if (streamId.isEmpty || serverUrl.isEmpty || username.isEmpty || _isDisposed) return;
    try {
      final shortEpgList = await _repository.fetchShortEpgFromApi(
        serverUrl: serverUrl,
        username: username,
        password: password,
        streamId: streamId,
      );

      if (_isDisposed || shortEpgList.isEmpty) return;

      setStateCallback(() {
        if (epgData is Map) {
          (epgData as Map)[streamId] = {'epg_listings': shortEpgList};
        } else {
          epgData = {streamId: {'epg_listings': shortEpgList}};
        }
        _cachedEpgChannelId = '';
      });
    } catch (e) {
      debugPrint('EPG çekme hatası: $e');
    }
  }

  String get currentStreamUrl => _buildStreamUrl(selectedChannelId);

  List<EpgProgramModel> get currentChannelPrograms {
    if (epgData == null || selectedChannelId.isEmpty) return [];

    if (_cachedEpgChannelId == selectedChannelId && _cachedEpgPrograms.isNotEmpty) {
      return _cachedEpgPrograms;
    }

    List<dynamic> rawList = [];
    dynamic epgSource = epgData;

    if (epgSource is Map) {
      epgSource = epgSource['epg_listings'] ?? epgSource['listings'] ?? epgSource;
    }

    if (epgSource is Map) {
      dynamic channelKeyData = epgSource[selectedChannelId];
      if (channelKeyData == null) {
        for (final entry in epgSource.entries) {
          if (entry.key.toString() == selectedChannelId) {
            channelKeyData = entry.value;
            break;
          }
        }
      }
      if (channelKeyData is Map) {
        rawList = channelKeyData['epg_listings'] ?? channelKeyData['listings'] ?? [];
      } else if (channelKeyData is List) {
        rawList = channelKeyData;
      }
    } else if (epgSource is List) {
      rawList = epgSource.where((item) {
        if (item is! Map) return false;
        final sId = (item['stream_id'] ?? item['channel_id'] ?? item['id'])?.toString();
        return sId == selectedChannelId;
      }).toList(growable: false);
    }

    final now = DateTime.now();
    final List<EpgProgramModel> parsedList = [];

    for (final item in rawList) {
      if (item is Map) {
        parsedList.add(EpgProgramModel.fromJson(Map<String, dynamic>.from(item), now));
      }
    }

    _cachedEpgChannelId = selectedChannelId;
    _cachedEpgPrograms = parsedList;

    return parsedList;
  }

  List<ChannelModel> get filteredChannels {
    if (channels.isEmpty) return const [];

    if (isSearching && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.toLowerCase().trim();
      return channels.where((ch) => ch.name.toLowerCase().contains(q)).toList(growable: false);
    }

    if (selectedCategoryId.isEmpty || selectedCategoryId == 'ALL') {
      return channels;
    }

    return _channelsByCategoryMap[selectedCategoryId] ?? const [];
  }
}