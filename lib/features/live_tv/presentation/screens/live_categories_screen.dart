// lib/features/live/presentation/screens/live_categories_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/core/constants/app_colors.dart';
import 'package:ilcin_tv/core/storage/view_settings_service.dart';
import 'package:ilcin_tv/core/widgets/category/category_settings_modal.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import 'package:ilcin_tv/core/widgets/category/category_grid_view.dart';
import 'package:ilcin_tv/core/widgets/category/category_layout.dart';
import 'package:ilcin_tv/core/widgets/category/category_sidebar_item_model.dart';

class LiveCategoriesScreen extends StatefulWidget {
  const LiveCategoriesScreen({super.key});

  @override
  State<LiveCategoriesScreen> createState() => _LiveCategoriesScreenState();
}

class _LiveCategoriesScreenState extends State<LiveCategoriesScreen> {
  bool _isLoading = true;
  List<dynamic> _categories = [];
  List<dynamic> _streams = [];
  List<CategorySidebarItemModel> _sidebarItems = [];
  
  String _selectedCategoryId = 'ALL';
  String _searchQuery = '';

  // Profil ve Görünüm Ayarları
  String? _profileId;
  ProfileModel? _activeProfile;
  bool _showTitles = true;
  SortOption _sortOption = SortOption.defaultOrder;

  final Color _accentColor = AppColors.liveTv;

  @override
  void initState() {
    super.initState();
    _loadRealDataFromDisk();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Detay sayfasından veya başka bir ekrandan dönüldüğünde aktif profili güncelle
    _refreshActiveProfile();
  }

  Future<void> _refreshActiveProfile() async {
    try {
      final isar = DatabaseService.db;
      final activeProfile = await isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .findFirst();

      if (mounted && activeProfile != null) {
        setState(() {
          _activeProfile = activeProfile;
        });
      }
    } catch (e) {
      debugPrint('Aktif profil yenilenirken hata: $e');
    }
  }

  Future<void> _loadRealDataFromDisk() async {
    setState(() => _isLoading = true);

    try {
      final isar = DatabaseService.db;
      final activeProfile = await isar.profileModels
          .filter()
          .isActivatedEqualTo(true)
          .findFirst();

      if (activeProfile != null) {
        final profileIdStr = activeProfile.id.toString();
        _profileId = profileIdStr;
        _activeProfile = activeProfile;

        // 1. ÖNCE Kategori ve Yayın Verilerini Oku
        final categoriesData = await DatabaseService.readJsonData(profileIdStr, 'live_categories');
        final streamsData = await DatabaseService.readJsonData(profileIdStr, 'live_streams');

        if (mounted) {
          final loadedCategories = (categoriesData is List) ? categoriesData : [];
          
          setState(() {
            _categories = loadedCategories;
            _streams = (streamsData is List) ? streamsData : [];

            _sidebarItems = loadedCategories.map((cat) {
              final mapCat = cat is Map<String, dynamic>
                  ? cat
                  : Map<String, dynamic>.from(cat as Map);
              return CategorySidebarItemModel.fromJson(mapCat);
            }).toList();

            if (_selectedCategoryId.isEmpty && _categories.isNotEmpty) {
              _selectedCategoryId = 'ALL';
            }
          });
        }

        // 2. SONRA Görünüm Ayarlarını Güvenli Şekilde Yükle
        try {
          final settings = await ViewSettingsService.loadSettings(
            profileId: profileIdStr,
            section: SectionType.liveTv,
          );
          if (mounted) {
            setState(() {
              _showTitles = settings.showTitles;
              _sortOption = settings.sortOption;
            });
          }
        } catch (settingError) {
          debugPrint('Görünüm ayarları okunurken hata: $settingError');
        }
      }
    } catch (e) {
      debugPrint('Disk verileri okunurken hata oluştu: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onSettingsChanged(bool showTitles, SortOption sortOption) {
    setState(() {
      _showTitles = showTitles;
      _sortOption = sortOption;
    });

    if (_profileId != null) {
      ViewSettingsService.saveSettings(
        profileId: _profileId!,
        section: SectionType.liveTv,
        showTitles: showTitles,
        sortOption: sortOption,
      );
    }
  }

  /// Kanalları seçilen sıralama seçeneğine göre sıralar
  List<dynamic> _getSortedChannels(List<dynamic> channels) {
    if (channels.isEmpty) return channels;
    final list = List<dynamic>.from(channels);

    switch (_sortOption) {
      case SortOption.nameAsc:
        list.sort((a, b) {
          final nameA = (a['name'] ?? '').toString().toLowerCase();
          final nameB = (b['name'] ?? '').toString().toLowerCase();
          return nameA.compareTo(nameB);
        });
        break;
      case SortOption.nameDesc:
        list.sort((a, b) {
          final nameA = (a['name'] ?? '').toString().toLowerCase();
          final nameB = (b['name'] ?? '').toString().toLowerCase();
          return nameB.compareTo(nameA);
        });
        break;
      case SortOption.newest:
        list.sort((a, b) {
          final idA = int.tryParse(a['stream_id']?.toString() ?? '0') ?? 0;
          final idB = int.tryParse(b['stream_id']?.toString() ?? '0') ?? 0;
          return idB.compareTo(idA);
        });
        break;
      case SortOption.defaultOrder:
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F1117),
        body: Center(
          child: CircularProgressIndicator(color: _accentColor),
        ),
      );
    }

    int favCount = _activeProfile?.favoriteLiveIds.length ?? 0;
    int historyCount = _activeProfile?.historyLiveIds.length ?? 0;

    final Map<String, int> specialCounts = {
      'ALL': _streams.length,
      'FAVORITES': favCount,
      'HISTORY': historyCount,
    };

    // 2. Optimize edilmiş arama ve kategori filtreleme
    final queryLower = _searchQuery.trim().toLowerCase();
    
    final filteredChannels = _streams.where((stream) {
      final streamId = stream['stream_id']?.toString() ?? stream['id']?.toString() ?? '';
      bool matchesCategory = false;

      if (_selectedCategoryId == 'ALL') {
        matchesCategory = true;
      } else if (_selectedCategoryId == 'FAVORITES') {
        matchesCategory = _activeProfile?.favoriteLiveIds.contains(streamId) ?? false;
      } else if (_selectedCategoryId == 'HISTORY') {
        matchesCategory = _activeProfile?.historyLiveIds.contains(streamId) ?? false;
      } else {
        matchesCategory = stream['category_id']?.toString() == _selectedCategoryId;
      }

      if (!matchesCategory) return false;
      if (queryLower.isEmpty) return true;

      final name = (stream['name'] ?? '').toString().toLowerCase();
      return name.contains(queryLower);
    }).toList();

    // 3. Filtrelenmiş kanalları sırala
    final sortedChannels = _getSortedChannels(filteredChannels);

    final Widget gridContentArea = CategoryGridView(
      items: sortedChannels,
      accentColor: _accentColor,
      childAspectRatio: 1,
      showTitles: _showTitles,
      emptyMessage: _categories.isEmpty
          ? "Kayıtlı kategori bulunamadı. Lütfen senkronizasyon yapın."
          : "Aradığınız kriterlere uygun kanal bulunamadı",
      onItemTap: (channel) async {
        // Detay sayfasından dönüldüğünde verilerin anında güncellenmesi için await kullanıldı
        await context.push(
          '/live-detail',
          extra: {
            'channel': channel,
            'selectedCategoryId': _selectedCategoryId,
            'channels': sortedChannels,
            'accentColor': _accentColor,
          },
        );

        if (mounted) {
          _loadRealDataFromDisk();
        }
      },
    );

    return CategoryLayout(
      title: "CANLI TV",
      icon: Icons.live_tv,
      accentColor: _accentColor,
      selectedCategoryId: _selectedCategoryId,
      showTitles: _showTitles,
      sortOption: _sortOption,
      onSettingsChanged: _onSettingsChanged,
      // Canlı TV'de yarım kalanlar ve son izlenenler sekmeleri gizleniyor:
      showHalfWatched: false,
      showSaved: false,
      showHistory: true,
      specialCounts: specialCounts,
      onSearchChanged: (query) {
        setState(() {
          _searchQuery = query;
        });
      },
      onSelectAll: () {
        setState(() {
          _selectedCategoryId = 'ALL';
          _searchQuery = '';
        });
      },
      sidebarItems: _sidebarItems.isEmpty
          ? [const CategorySidebarItemModel(id: '', name: 'Kategori Bulunamadı')]
          : _sidebarItems,
      onCategorySelected: (id) {
        setState(() {
          _selectedCategoryId = id;
          _searchQuery = '';
        });
      },
      gridContentArea: gridContentArea,
    );
  }
}