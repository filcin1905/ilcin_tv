// lib/features/series/presentation/screens/series_categories_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isar/isar.dart';
import 'package:ilcin_tv/core/storage/database_service.dart';
import 'package:ilcin_tv/core/storage/view_settings_service.dart';
import 'package:ilcin_tv/core/widgets/category/category_settings_modal.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import 'package:ilcin_tv/features/auth/providers/active_profile_provider.dart';
import 'package:ilcin_tv/core/widgets/category/category_grid_view.dart';
import 'package:ilcin_tv/core/widgets/category/category_layout.dart';
import 'package:ilcin_tv/core/widgets/category/category_sidebar_item_model.dart';

class SeriesCategoriesScreen extends ConsumerStatefulWidget {
  const SeriesCategoriesScreen({super.key});

  @override
  ConsumerState<SeriesCategoriesScreen> createState() => _SeriesCategoriesScreenState();
}

class _SeriesCategoriesScreenState extends ConsumerState<SeriesCategoriesScreen> {
  bool _isLoading = true;
  List<dynamic> _categories = [];
  List<dynamic> _seriesList = [];
  List<CategorySidebarItemModel> _sidebarItems = [];

  String _selectedCategoryId = 'ALL';
  String _searchQuery = '';

  String? _profileId;
  bool _showTitles = true;
  SortOption _sortOption = SortOption.defaultOrder;

  final Color _accentColor = Colors.green;

  @override
  void initState() {
    super.initState();
    _loadDataFromDisk();
  }

  Future<void> _loadDataFromDisk() async {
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

        final categoriesData = await DatabaseService.readJsonData(profileIdStr, 'series_categories');
        final seriesData = await DatabaseService.readJsonData(profileIdStr, 'series_list');

        if (mounted) {
          final loadedCategories = (categoriesData is List) ? categoriesData : [];

          setState(() {
            _categories = loadedCategories;
            _seriesList = (seriesData is List) ? seriesData : [];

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

        try {
          final settings = await ViewSettingsService.loadSettings(
            profileId: profileIdStr,
            section: SectionType.series,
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
      debugPrint('Veriler yüklenirken hata oluştu: $e');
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
        section: SectionType.series,
        showTitles: showTitles,
        sortOption: sortOption,
      );
    }
  }

  List<dynamic> _getSortedSeries(List<dynamic> seriesList, ProfileModel? activeProfile) {
    if (seriesList.isEmpty) return seriesList;
    final list = List<dynamic>.from(seriesList);

    if (_selectedCategoryId == 'HISTORY') {
      list.sort((a, b) {
        final idA = a['series_id']?.toString() ?? a['id']?.toString() ?? '';
        final idB = b['series_id']?.toString() ?? b['id']?.toString() ?? '';

        final idxA = activeProfile?.watchParentSeriesIds.indexOf(idA) ?? -1;
        final idxB = activeProfile?.watchParentSeriesIds.indexOf(idB) ?? -1;

        final progA = (idxA != -1 && idxA < (activeProfile?.watchParentSeriesProgressValues.length ?? 0))
            ? activeProfile!.watchParentSeriesProgressValues[idxA]
            : 0.0;
        final progB = (idxB != -1 && idxB < (activeProfile?.watchParentSeriesProgressValues.length ?? 0))
            ? activeProfile!.watchParentSeriesProgressValues[idxB]
            : 0.0;

        final isHalfA = progA > 0.0 && progA < 0.95;
        final isHalfB = progB > 0.0 && progB < 0.95;

        // 1. Öncelik: Yarım kalan diziler en üste
        if (isHalfA && !isHalfB) return -1;
        if (!isHalfA && isHalfB) return 1;

        // 2. Öncelik: En son izlenme sırasına göre
        final indexA = idxA == -1 ? 99999 : idxA;
        final indexB = idxB == -1 ? 99999 : idxB;
        return indexA.compareTo(indexB);
      });
      return list;
    }

    switch (_sortOption) {
      case SortOption.nameAsc:
        list.sort((a, b) {
          final nameA = (a['name'] ?? a['title'] ?? '').toString().toLowerCase();
          final nameB = (b['name'] ?? b['title'] ?? '').toString().toLowerCase();
          return nameA.compareTo(nameB);
        });
        break;
      case SortOption.nameDesc:
        list.sort((a, b) {
          final nameA = (a['name'] ?? a['title'] ?? '').toString().toLowerCase();
          final nameB = (b['name'] ?? b['title'] ?? '').toString().toLowerCase();
          return nameB.compareTo(nameA);
        });
        break;
      case SortOption.newest:
        list.sort((a, b) {
          final idA = int.tryParse(a['series_id']?.toString() ?? '0') ?? 0;
          final idB = int.tryParse(b['series_id']?.toString() ?? '0') ?? 0;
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
    // Veritabanındaki Aktif Profil değişikliklerini CANLI DİNLİYORUZ
    final activeProfileAsync = ref.watch(activeProfileStreamProvider);
    final ProfileModel? activeProfile = activeProfileAsync.valueOrNull;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F1117),
        body: Center(
          child: CircularProgressIndicator(color: _accentColor),
        ),
      );
    }

    // 1. Sidebar Sayaçları (Real-Time veriden anında hesaplanır)
    int favCount = activeProfile?.favoriteSeriesIds.length ?? 0;
    int historyCount = 0;

    if (activeProfile != null) {
      for (int i = 0; i < activeProfile.watchParentSeriesIds.length; i++) {
        if (i < activeProfile.watchParentSeriesProgressValues.length) {
          final progress = activeProfile.watchParentSeriesProgressValues[i];
          if (progress > 0.0) {
            historyCount++;
          }
        }
      }
    }

    final Map<String, int> specialCounts = {
      'ALL': _seriesList.length,
      'FAVORITES': favCount,
      'HISTORY': historyCount,
    };

    // 2. Filtreleme Mantığı (Canlı profil verisiyle filtreleme)
    final queryLower = _searchQuery.trim().toLowerCase();

    final filteredSeries = _seriesList.where((series) {
      final seriesId = series['series_id']?.toString() ?? series['id']?.toString() ?? '';
      bool matchesCategory = false;

      if (_selectedCategoryId == 'ALL') {
        matchesCategory = true;
      } else if (_selectedCategoryId == 'FAVORITES') {
        matchesCategory = activeProfile?.favoriteSeriesIds.contains(seriesId) ?? false;
      } else if (_selectedCategoryId == 'HISTORY') {
        if (activeProfile != null) {
          final index = activeProfile.watchParentSeriesIds.indexOf(seriesId);
          if (index != -1 && index < activeProfile.watchParentSeriesProgressValues.length) {
            final progress = activeProfile.watchParentSeriesProgressValues[index];
            matchesCategory = progress > 0.0;
          }
        }
      } else {
        matchesCategory = series['category_id']?.toString() == _selectedCategoryId;
      }

      if (!matchesCategory) return false;
      if (queryLower.isEmpty) return true;

      final name = (series['name'] ?? series['title'] ?? '').toString().toLowerCase();
      return name.contains(queryLower);
    }).toList();

    final sortedSeries = _getSortedSeries(filteredSeries, activeProfile);

    final Widget gridContentArea = CategoryGridView(
      items: sortedSeries,
      accentColor: _accentColor,
      showTitles: _showTitles,
      showProgress: _selectedCategoryId == 'HISTORY',
      emptyMessage: _categories.isEmpty
          ? "Kayıtlı kategori bulunamadı. Lütfen senkronizasyon yapın."
          : "Aradığınız kriterlere uygun dizi bulunamadı",
      onItemTap: (series) async {
        await context.push(
          '/series-detail',
          extra: {
            'series': series,
            'accentColor': _accentColor,
          },
        );
      },
    );

    return CategoryLayout(
      title: "DİZİLER",
      icon: Icons.video_library_rounded,
      accentColor: _accentColor,
      selectedCategoryId: _selectedCategoryId,
      showTitles: _showTitles,
      sortOption: _sortOption,
      onSettingsChanged: _onSettingsChanged,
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